class_name Mechanism
extends Interactable
## Механизмы посерьёзнее: колодец, водяное колесо, наковальня, мастерская, врата,
## сигнальный факел. Один скрипт на все — чем именно он будет, задаёт поле mech_kind.
##
## В items_data.gd у каждого механизма своя сцена (well.tscn, gate.tscn …),
## внутри сцены — этот скрипт и нужное значение mech_kind.
##
## Что умеет каждый:
##   колодец      — ПКМ напиться; вода в нём не кончается никогда;
##   водяное колесо — крутится; если под ним вода (море, водоём, бак) — даёт «привод»:
##                  станции в радиусе power_radius куют и строят легче (сложность ×0.78);
##   наковальня   — станция "anvil" (гвозди, железные пластины);
##   мастерская   — станция "workshop" (врата, водяное колесо);
##   врата        — ПКМ открыть/закрыть, створки расходятся, проход свободен;
##   сигнальный факел — ПКМ зажечь/погасить; при налёте дикарей вспыхивает сам и
##                  светит далеко — его видно с края деревни.
##
## Сохранение: врата помнят, открыты ли они; факел — горит ли и сколько осталось.

enum MechKind { WELL, WATER_WHEEL, ANVIL, WORKSHOP, GATE, BEACON }

@export var mech_kind: int = MechKind.WELL

@export_group("Колодец")
## Сколько жажды восстанавливает глоток из колодца.
@export var restore_thirst: float = 50.0

@export_group("Водяное колесо")
## Радиус привода: станции ближе этого расстояния получают бонус.
@export var power_radius: float = 12.0
## Множитель сложности крафта у станции с приводом (0.78 — на 22 % легче).
@export var power_craft_factor: float = 0.78
## Скорость вращения, градусов в секунду: с водой и без.
@export var wheel_speed_powered: float = 150.0
@export var wheel_speed_idle: float = 18.0

@export_group("Сигнальный факел")
@export var burn_time: float = 900.0
@export var light_energy: float = 2.8
@export var light_range: float = 16.0

@export_group("Врата")
@export var gate_half_width: float = 1.9
@export var gate_height: float = 2.5

var is_open: bool = false
var lit: bool = false
var time_left: float = 900.0
var powered: bool = false

var _pivot_left: Node3D = null
var _pivot_right: Node3D = null
var _gate_shapes: Array[CollisionShape3D] = []
var _wheel: Node3D = null
var _flame: MeshInstance3D = null
var _flame_mat: StandardMaterial3D = null
var _light: OmniLight3D = null
var _power_timer: float = 0.0


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = _default_name()
	super._ready()
	time_left = burn_time
	_build()
	if mech_kind == MechKind.WELL:
		add_to_group("water_source")
		add_to_group("well")
	elif mech_kind == MechKind.WATER_WHEEL:
		add_to_group("water_wheel")
		refresh_power()
	elif mech_kind == MechKind.ANVIL or mech_kind == MechKind.WORKSHOP:
		add_to_group("station")
	elif mech_kind == MechKind.BEACON:
		add_to_group("beacon")
		_connect_raid()
	if mech_kind == MechKind.BEACON:
		_update_beacon_visual()


func _default_name() -> String:
	match mech_kind:
		MechKind.WELL:
			return "Колодец"
		MechKind.WATER_WHEEL:
			return "Водяное колесо"
		MechKind.ANVIL:
			return "Наковальня"
		MechKind.WORKSHOP:
			return "Мастерская"
		MechKind.GATE:
			return "Врата"
		MechKind.BEACON:
			return "Сигнальный факел"
	return "Механизм"


func _process(delta: float) -> void:
	if mech_kind == MechKind.WATER_WHEEL:
		_spin_wheel(delta)
	elif mech_kind == MechKind.BEACON:
		_burn_beacon(delta)


func _physics_process(delta: float) -> void:
	if mech_kind != MechKind.WATER_WHEEL:
		return
	_power_timer -= delta
	if _power_timer > 0.0:
		return
	_power_timer = 0.5
	refresh_power()


# ---------------------------------------------------------------- Вопросы о механизме

func get_mech_kind() -> int:
	return mech_kind


## Станция: её id для меню крафта («anvil», «workshop», у остальных — пусто).
func get_station_id() -> String:
	match mech_kind:
		MechKind.ANVIL:
			return "anvil"
		MechKind.WORKSHOP:
			return "workshop"
	return ""


## Работает ли водяное колесо (под ним есть вода).
func is_powered() -> bool:
	return powered


func is_lit() -> bool:
	return lit


func is_gate_open() -> bool:
	return is_open


# ---------------------------------------------------------------- Взаимодействие

func can_interact() -> bool:
	if mech_kind == MechKind.WATER_WHEEL:
		return false
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	match mech_kind:
		MechKind.WELL:
			return "ПКМ — напиться: Колодец (вода никогда не кончается)"
		MechKind.ANVIL:
			return "ПКМ — работать: %s" % display_name
		MechKind.WORKSHOP:
			return "ПКМ — работать: %s" % display_name
		MechKind.GATE:
			return "ПКМ — %s врата" % ("закрыть" if is_open else "открыть")
		MechKind.BEACON:
			return "ПКМ — %s сигнальный факел" % ("погасить" if lit else "зажечь")
	return ""


func _on_interact(actor: Node) -> void:
	match mech_kind:
		MechKind.WELL:
			_drink(actor)
		MechKind.ANVIL, MechKind.WORKSHOP:
			_open_station()
		MechKind.GATE:
			toggle_gate()
		MechKind.BEACON:
			toggle_beacon()


func _drink(actor: Node) -> void:
	if actor == null:
		return
	var needs_node: Variant = actor.get("needs")
	if needs_node == null:
		Events.action_failed.emit("Нельзя напиться")
		return
	needs_node.drink(restore_thirst)
	Audio.play(&"drink", -6.0, 0.06)
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 1.0)
	Events.notice.emit("Вы напились из колодца")


func _open_station() -> void:
	var menu: Node = get_tree().get_first_node_in_group("crafting_menu")
	if menu == null:
		Events.action_failed.emit("Меню крафта не найдено")
		return
	if menu.has_method("open_at_station"):
		# Позиция нужна, чтобы меню знало, работает ли рядом водяное колесо.
		menu.call("open_at_station", get_station_id(), global_position)


# ---------------------------------------------------------------- Врата

func toggle_gate() -> void:
	is_open = not is_open
	_apply_gate_state(true)
	Events.notice.emit("Врата %s" % ("открыты" if is_open else "закрыты"))


func _apply_gate_state(animate: bool) -> void:
	var left_target: float = deg_to_rad(-100.0) if is_open else 0.0
	var right_target: float = deg_to_rad(100.0) if is_open else 0.0
	if _pivot_left != null:
		if animate:
			var tw_left: Tween = create_tween()
			tw_left.tween_property(_pivot_left, "rotation:y", left_target, 0.3)
		else:
			_pivot_left.rotation.y = left_target
	if _pivot_right != null:
		if animate:
			var tw_right: Tween = create_tween()
			tw_right.tween_property(_pivot_right, "rotation:y", right_target, 0.3)
		else:
			_pivot_right.rotation.y = right_target
	for shape in _gate_shapes:
		if shape != null and is_instance_valid(shape):
			shape.set_deferred("disabled", is_open)


# ---------------------------------------------------------------- Сигнальный факел

func toggle_beacon() -> void:
	lit = not lit
	if lit:
		time_left = burn_time
	_update_beacon_visual()
	Events.notice.emit("Сигнальный факел %s" % ("зажжён" if lit else "погашен"))


func _burn_beacon(delta: float) -> void:
	if not lit:
		return
	time_left = maxf(0.0, time_left - delta)
	if time_left <= 0.0:
		lit = false
		_update_beacon_visual()
		Events.action_failed.emit("Сигнальный факел прогорел")


func _update_beacon_visual() -> void:
	if _flame != null:
		_flame.visible = lit
	if _light != null:
		_light.light_energy = light_energy if lit else 0.0
	if _flame_mat != null:
		_flame_mat.emission_energy_multiplier = 2.6 if lit else 0.0


func _connect_raid() -> void:
	if not Events.raid_started.is_connected(_on_raid_started):
		Events.raid_started.connect(_on_raid_started)


func _on_raid_started(_raid_index: int, _wave_size: int) -> void:
	if lit:
		return
	lit = true
	time_left = burn_time
	_update_beacon_visual()
	Events.action_failed.emit("Сигнальный факел вспыхнул — дикари идут!")


# ---------------------------------------------------------------- Водяное колесо

## Перепроверить, есть ли под колесом вода, и запомнить результат.
func refresh_power() -> void:
	powered = _water_nearby()
	if _wheel != null:
		_wheel.set_meta("origin_powered", powered)


func _water_nearby() -> bool:
	if _point_in_water(global_position + Vector3.UP * 0.6):
		return true
	# Рядом бак с водой или колодец — тоже годятся: колесо крутит вода из них.
	for node in get_tree().get_nodes_in_group("water_source"):
		if node == self or not is_instance_valid(node) or not (node is Node3D):
			continue
		if (node as Node3D).global_position.distance_to(global_position) <= 4.0:
			return true
	return false


func _point_in_water(point: Vector3) -> bool:
	if not is_inside_tree():
		return false
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state
	if space == null:
		return false
	var params: PhysicsPointQueryParameters3D = PhysicsPointQueryParameters3D.new()
	params.position = point
	params.collide_with_areas = true
	params.collide_with_bodies = false
	var hits: Array[Dictionary] = space.intersect_point(params, 4)
	for hit in hits:
		var collider: Variant = hit.get("collider")
		if collider is Node and (collider as Node).is_in_group("water"):
			return true
	return false


func _spin_wheel(delta: float) -> void:
	if _wheel == null:
		return
	var speed: float = wheel_speed_powered if powered else wheel_speed_idle
	_wheel.rotation.x -= deg_to_rad(speed) * delta


# ---------------------------------------------------------------- Постройка модели

func _build() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	match mech_kind:
		MechKind.WELL:
			_build_well(visual)
		MechKind.WATER_WHEEL:
			_build_water_wheel(visual)
		MechKind.ANVIL:
			_build_anvil(visual)
		MechKind.WORKSHOP:
			_build_workshop(visual)
		MechKind.GATE:
			_build_gate(visual)
		MechKind.BEACON:
			_build_beacon(visual)
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func _build_well(visual: Node3D) -> void:
	var stone_a: Color = Color("#8A8F97")
	var stone_b: Color = Color("#6E737A")
	var wood: Color = Color("#8B5A2B")
	var wood_dark: Color = Color("#5E3B1E")

	# Кольцо из камней.
	var stones: int = 10
	for i in range(stones):
		var ang: float = TAU * float(i) / float(stones)
		var pos: Vector3 = Vector3(cos(ang) * 0.92, 0.45, sin(ang) * 0.92)
		var block: MeshInstance3D = _add_box(
			visual,
			pos,
			Vector3(0.52, 0.9, 0.32),
			stone_a if i % 2 == 0 else stone_b
		)
		block.rotation.y = -ang

	# Вода на дне.
	var water: MeshInstance3D = _add_cylinder(visual, Vector3(0.0, 0.62, 0.0), 0.72, 0.08, Color("#3E7FB0"), 16)
	if water != null:
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# Стойки, крыша, ворот с ведром.
	_add_box(visual, Vector3(-0.95, 1.55, 0.0), Vector3(0.16, 1.5, 0.16), wood_dark)
	_add_box(visual, Vector3(0.95, 1.55, 0.0), Vector3(0.16, 1.5, 0.16), wood_dark)
	var roof_left: MeshInstance3D = _add_box(visual, Vector3(-0.45, 2.36, 0.0), Vector3(1.5, 0.12, 1.3), wood)
	if roof_left != null:
		roof_left.rotation_degrees = Vector3(0.0, 0.0, 32.0)
	var roof_right: MeshInstance3D = _add_box(visual, Vector3(0.45, 2.36, 0.0), Vector3(1.5, 0.12, 1.3), wood)
	if roof_right != null:
		roof_right.rotation_degrees = Vector3(0.0, 0.0, -32.0)
	_add_cylinder(visual, Vector3(0.0, 1.92, 0.0), 0.07, 2.0, wood_dark, 8, Vector3(0.0, 0.0, 90.0))
	_add_cylinder(visual, Vector3(0.0, 1.62, 0.0), 0.03, 0.55, Color("#C9B48A"), 6)
	_add_cylinder(visual, Vector3(0.0, 1.2, 0.0), 0.16, 0.26, Color("#7A4B22"), 10)
	var handle: MeshInstance3D = _add_box(visual, Vector3(1.12, 1.92, 0.0), Vector3(0.1, 0.1, 0.5), wood_dark)
	if handle != null:
		handle.rotation_degrees = Vector3(90.0, 0.0, 0.0)

	_add_collision_cylinder(Vector3(0.0, 0.55, 0.0), 1.05, 1.1)


func _build_water_wheel(visual: Node3D) -> void:
	var wood: Color = Color("#7A4B22")
	var wood_dark: Color = Color("#4E2E18")

	# Станина.
	_add_box(visual, Vector3(-1.25, 0.85, 0.0), Vector3(0.22, 1.7, 0.22), wood_dark)
	_add_box(visual, Vector3(1.25, 0.85, 0.0), Vector3(0.22, 1.7, 0.22), wood_dark)
	_add_box(visual, Vector3(0.0, 1.7, 0.0), Vector3(2.7, 0.18, 0.18), wood_dark)
	var brace_left: MeshInstance3D = _add_box(visual, Vector3(-0.85, 0.72, 0.0), Vector3(1.0, 0.12, 0.12), wood)
	if brace_left != null:
		brace_left.rotation_degrees = Vector3(0.0, 0.0, 30.0)
	var brace_right: MeshInstance3D = _add_box(visual, Vector3(0.85, 0.72, 0.0), Vector3(1.0, 0.12, 0.12), wood)
	if brace_right != null:
		brace_right.rotation_degrees = Vector3(0.0, 0.0, -30.0)

	# Ось колеса.
	_add_cylinder(visual, Vector3(0.0, 1.45, 0.0), 0.1, 2.4, Color("#5B4630"), 8, Vector3(0.0, 0.0, 90.0))

	# Само колесо: крутится вокруг оси X (то есть в плоскости YZ).
	_wheel = Node3D.new()
	_wheel.name = "Wheel"
	_wheel.position = Vector3(0.0, 1.45, 0.0)
	visual.add_child(_wheel)

	var rim: MeshInstance3D = MeshInstance3D.new()
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = 0.92
	torus.outer_radius = 1.08
	torus.rings = 16
	torus.ring_segments = 8
	rim.mesh = torus
	rim.material_override = _mat(wood)
	rim.rotation_degrees = Vector3(0.0, 0.0, 90.0)
	_wheel.add_child(rim)

	var spokes: int = 8
	for i in range(spokes):
		var ang: float = TAU * float(i) / float(spokes)
		var spoke: MeshInstance3D = _add_box(
			_wheel,
			Vector3(0.0, cos(ang) * 0.52, sin(ang) * 0.52),
			Vector3(0.12, 1.04, 0.12),
			wood_dark
		)
		spoke.rotation_degrees = Vector3(rad_to_deg(ang), 0.0, 0.0)
		var paddle: MeshInstance3D = _add_box(
			_wheel,
			Vector3(0.0, cos(ang) * 1.06, sin(ang) * 1.06),
			Vector3(0.5, 0.12, 0.18),
			wood
		)
		paddle.rotation_degrees = Vector3(rad_to_deg(ang), 0.0, 0.0)

	_add_collision_box(Vector3(0.0, 0.95, 0.0), Vector3(2.7, 1.9, 1.0))


func _build_anvil(visual: Node3D) -> void:
	var wood: Color = Color("#6B4423")
	var metal: Color = Color("#8E979F")
	var metal_dark: Color = Color("#5F686F")

	# Пень и наковальня.
	_add_cylinder(visual, Vector3(0.0, 0.34, 0.0), 0.38, 0.68, wood, 10)
	_add_box(visual, Vector3(0.0, 0.72, 0.0), Vector3(0.56, 0.1, 0.34), metal_dark)
	_add_box(visual, Vector3(0.0, 0.86, 0.0), Vector3(0.8, 0.22, 0.32), metal)
	var horn: MeshInstance3D = _add_cylinder(visual, Vector3(0.55, 0.86, 0.0), 0.1, 0.42, metal, 8, Vector3(0.0, 0.0, 90.0))
	if horn != null:
		horn.scale = Vector3(1.0, 1.0, 1.0)
	var horn_tip: MeshInstance3D = MeshInstance3D.new()
	var cone: CylinderMesh = CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.1
	cone.height = 0.22
	cone.radial_segments = 8
	cone.rings = 1
	horn_tip.mesh = cone
	horn_tip.material_override = _mat(metal)
	horn_tip.position = Vector3(0.78, 0.86, 0.0)
	horn_tip.rotation_degrees = Vector3(0.0, 0.0, -90.0)
	visual.add_child(horn_tip)

	# Молот на пне.
	var hammer_handle: MeshInstance3D = _add_box(visual, Vector3(-0.5, 0.8, 0.28), Vector3(0.06, 0.06, 0.5), wood)
	if hammer_handle != null:
		hammer_handle.rotation_degrees = Vector3(0.0, 32.0, 0.0)
	_add_box(visual, Vector3(-0.34, 0.8, 0.5), Vector3(0.26, 0.14, 0.14), metal_dark)

	_add_collision_box(Vector3(0.0, 0.5, 0.0), Vector3(1.1, 1.0, 0.7))


func _build_workshop(visual: Node3D) -> void:
	var wood: Color = Color("#8B5A2B")
	var wood_dark: Color = Color("#5E3B1E")
	var metal: Color = Color("#9AA3AD")

	# Стол, ножки, полка под столешницей.
	_add_box(visual, Vector3(0.0, 1.0, 0.0), Vector3(2.8, 0.18, 1.3), wood)
	_add_box(visual, Vector3(-1.2, 0.5, -0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(1.2, 0.5, -0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(-1.2, 0.5, 0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(1.2, 0.5, 0.5), Vector3(0.16, 1.0, 0.16), wood_dark)
	_add_box(visual, Vector3(0.0, 0.42, 0.0), Vector3(2.4, 0.08, 1.0), wood_dark)

	# Задняя стойка с инструментами и навес.
	_add_box(visual, Vector3(0.0, 1.72, -0.64), Vector3(2.9, 1.3, 0.12), wood_dark)
	_add_box(visual, Vector3(0.0, 2.42, -0.2), Vector3(3.1, 0.12, 1.5), Color("#A9743F"))
	_add_box(visual, Vector3(-1.35, 2.15, 0.42), Vector3(0.16, 2.05, 0.16), wood_dark)
	_add_box(visual, Vector3(1.35, 2.15, 0.42), Vector3(0.16, 2.05, 0.16), wood_dark)
	_add_box(visual, Vector3(-0.7, 1.85, -0.56), Vector3(0.08, 0.7, 0.08), wood)
	_add_box(visual, Vector3(-0.7, 2.2, -0.56), Vector3(0.4, 0.18, 0.14), metal)
	_add_box(visual, Vector3(0.45, 1.8, -0.56), Vector3(0.08, 0.86, 0.08), metal, Vector3(0.0, 0.0, 10.0))

	# Тиски на столе.
	_add_box(visual, Vector3(0.95, 1.16, 0.28), Vector3(0.34, 0.2, 0.26), metal)
	_add_box(visual, Vector3(0.95, 1.28, 0.28), Vector3(0.14, 0.14, 0.3), metal)

	# Шестерёнка над столом — знак, что здесь делают механизмы.
	_add_cylinder(visual, Vector3(0.0, 1.62, -0.54), 0.32, 0.08, Color("#B08A4A"), 12, Vector3(90.0, 0.0, 0.0))
	for i in range(6):
		var ang: float = TAU * float(i) / 6.0
		_add_box(
			visual,
			Vector3(cos(ang) * 0.37, 1.62 + sin(ang) * 0.37, -0.54),
			Vector3(0.12, 0.12, 0.08),
			Color("#B08A4A")
		)

	_add_collision_box(Vector3(0.0, 1.1, 0.0), Vector3(3.0, 2.3, 1.5))


func _build_gate(visual: Node3D) -> void:
	var wood: Color = Color("#7A4B22")
	var wood_dark: Color = Color("#4E2E18")
	var stone: Color = Color("#7E848C")

	var half: float = gate_half_width
	var height: float = gate_height
	var leaf: float = half - 0.05

	# Каменные столбы.
	_add_box(visual, Vector3(-half - 0.3, 1.5, 0.0), Vector3(0.44, 3.0, 0.44), stone)
	_add_box(visual, Vector3(half + 0.3, 1.5, 0.0), Vector3(0.44, 3.0, 0.44), stone)
	# Верхняя перекладина.
	_add_box(visual, Vector3(0.0, height + 0.42, 0.0), Vector3(half * 2.0 + 1.1, 0.24, 0.36), wood_dark)

	# Левая створка: петли слева, полотно идёт вправо.
	_pivot_left = Node3D.new()
	_pivot_left.name = "GateLeft"
	_pivot_left.position = Vector3(-half, 0.0, 0.0)
	visual.add_child(_pivot_left)
	_add_box(_pivot_left, Vector3(leaf * 0.5, height * 0.5, 0.0), Vector3(leaf, height, 0.12), wood)
	for i in range(4):
		_add_box(_pivot_left, Vector3(leaf * 0.5, 0.35 + float(i) * 0.62, 0.08), Vector3(leaf * 0.92, 0.12, 0.06), wood_dark)
	_add_box(_pivot_left, Vector3(leaf - 0.16, 1.25, 0.14), Vector3(0.1, 0.4, 0.1), Color("#3A2A20"))

	# Правая створка: петли справа, полотно идёт влево.
	_pivot_right = Node3D.new()
	_pivot_right.name = "GateRight"
	_pivot_right.position = Vector3(half, 0.0, 0.0)
	visual.add_child(_pivot_right)
	_add_box(_pivot_right, Vector3(-leaf * 0.5, height * 0.5, 0.0), Vector3(leaf, height, 0.12), wood)
	for i in range(4):
		_add_box(_pivot_right, Vector3(-leaf * 0.5, 0.35 + float(i) * 0.62, 0.08), Vector3(leaf * 0.92, 0.12, 0.06), wood_dark)
	_add_box(_pivot_right, Vector3(-leaf + 0.16, 1.25, 0.14), Vector3(0.1, 0.4, 0.1), Color("#3A2A20"))

	# Коллизии створок (когда врата открыты — отключаются).
	_gate_shapes.clear()
	_gate_shapes.append(_add_collision_box(Vector3(-half * 0.5, height * 0.5, 0.0), Vector3(leaf, height, 0.2)))
	_gate_shapes.append(_add_collision_box(Vector3(half * 0.5, height * 0.5, 0.0), Vector3(leaf, height, 0.2)))
	# Столбы твёрдые всегда.
	_add_collision_box(Vector3(-half - 0.3, 1.5, 0.0), Vector3(0.5, 3.0, 0.5))
	_add_collision_box(Vector3(half + 0.3, 1.5, 0.0), Vector3(0.5, 3.0, 0.5))


func _build_beacon(visual: Node3D) -> void:
	var wood: Color = Color("#6B4423")
	var wood_dark: Color = Color("#3E2716")

	# Шест с подкосами.
	_add_cylinder(visual, Vector3(0.0, 1.6, 0.0), 0.1, 3.2, wood, 8)
	var brace_left: MeshInstance3D = _add_box(visual, Vector3(-0.35, 0.55, 0.0), Vector3(0.8, 0.1, 0.1), wood_dark)
	if brace_left != null:
		brace_left.rotation_degrees = Vector3(0.0, 0.0, 36.0)
	var brace_right: MeshInstance3D = _add_box(visual, Vector3(0.35, 0.55, 0.0), Vector3(0.8, 0.1, 0.1), wood_dark)
	if brace_right != null:
		brace_right.rotation_degrees = Vector3(0.0, 0.0, -36.0)
	# Корзина для огня.
	_add_cylinder(visual, Vector3(0.0, 3.28, 0.0), 0.44, 0.42, Color("#4A3520"), 10)
	_add_cylinder(visual, Vector3(0.0, 3.08, 0.0), 0.48, 0.08, Color("#2A1C12"), 10)

	# Огонь.
	_flame = MeshInstance3D.new()
	var flame_mesh: CylinderMesh = CylinderMesh.new()
	flame_mesh.top_radius = 0.0
	flame_mesh.bottom_radius = 0.36
	flame_mesh.height = 0.8
	flame_mesh.radial_segments = 10
	flame_mesh.rings = 1
	_flame.mesh = flame_mesh
	_flame_mat = StandardMaterial3D.new()
	_flame_mat.albedo_color = Color("#FFB055")
	_flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_flame_mat.emission_enabled = true
	_flame_mat.emission = Color("#FF7A1A")
	SurfaceTextures.make_matte(_flame_mat)
	_flame_mat.emission_energy_multiplier = 2.6
	_flame.material_override = _flame_mat
	_flame.position = Vector3(0.0, 3.85, 0.0)
	_flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.add_child(_flame)

	_light = OmniLight3D.new()
	_light.position = Vector3(0.0, 3.9, 0.0)
	_light.light_color = Color("#FFB46A")
	_light.light_energy = 0.0
	_light.omni_range = light_range
	_light.omni_attenuation = 1.3
	_light.shadow_enabled = false
	visual.add_child(_light)

	_add_collision_cylinder(Vector3(0.0, 1.6, 0.0), 0.18, 3.2)


# ---------------------------------------------------------------- Мелкие помощники

func _mat(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	SurfaceTextures.make_matte(m)
	return m


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, rot_deg: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_cylinder(
	parent: Node3D,
	pos: Vector3,
	radius: float,
	height: float,
	color: Color,
	segments: int = 8,
	rot_deg: Vector3 = Vector3.ZERO
) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	parent.add_child(mi)
	return mi


func _add_collision_box(pos: Vector3, size: Vector3) -> CollisionShape3D:
	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = pos
	add_child(col)
	return col


func _add_collision_cylinder(pos: Vector3, radius: float, height: float) -> CollisionShape3D:
	var col: CollisionShape3D = CollisionShape3D.new()
	var shape: CylinderShape3D = CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	col.shape = shape
	col.position = pos
	add_child(col)
	return col


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	return {
		"mech_kind": mech_kind,
		"open": is_open,
		"lit": lit,
		"time_left": time_left,
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("mech_kind"):
		mech_kind = int(data["mech_kind"])
	if data.has("open"):
		is_open = bool(data["open"])
		_apply_gate_state(false)
	if data.has("lit"):
		lit = bool(data["lit"])
	if data.has("time_left"):
		time_left = clampf(float(data["time_left"]), 0.0, burn_time)
	_update_beacon_visual()
	if mech_kind == MechKind.WATER_WHEEL:
		refresh_power()
