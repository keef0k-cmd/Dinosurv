class_name PlaceableBlock
extends Interactable
## Универсальный блок-постройка: стена, забор, дверь, лестница, бак с водой, ловушка.
##
## Один скрипт на все блоки; чем именно он будет — задаёт поле block_kind.
## В items_data.gd у каждого блока своя сцена (wall.tscn, door.tscn …),
## внутри сцены — этот скрипт и нужное значение block_kind.
##
## Управление:
##   дверь — ПКМ открыть/закрыть (проходить можно только в открытую);
##   лестница — просто ходите, подъём плавный (внутри скрытый пандус);
##   бак — ПКМ напиться (наполняется дождём сам, запас воды не бесконечный);
##   ловушка — наступают звери и люди, получают урон; ПКМ — взвести/снять;
##   стена и забор — просто стоят и защищают.
##
## Сохранение: двери помнят, открыты ли они; бак — сколько в нём воды;
## ловушка — взведена ли.

enum BlockKind { WALL, FENCE, DOOR, STAIRS, TROUGH, TRAP }

@export var block_kind: int = BlockKind.WALL

@export_group("Размеры")
@export var block_width: float = 2.4
@export var block_height: float = 2.2
@export var block_depth: float = 0.3

@export_group("Лестница")
## Высота, на которую поднимает лестница, и её длина.
@export var stairs_rise: float = 2.2
@export var stairs_run: float = 3.2
@export var stairs_steps: int = 5

@export_group("Бак")
@export var water_capacity: float = 100.0
@export var water_per_drink: float = 40.0
@export var restore_thirst: float = 45.0
## Сколько воды прибавляется в секунду (дождь, роса, конденсат).
@export var water_refill_per_second: float = 0.35

@export_group("Ловушка")
@export var trap_damage: float = 18.0
@export var trap_cooldown: float = 2.0
@export var trap_armed: bool = true

var is_open: bool = false
var water: float = 100.0
var armed: bool = true

var _pivot: Node3D = null
var _door_shape: CollisionShape3D = null
var _water_mesh: MeshInstance3D = null
var _trap_visual: Node3D = null
var _area: Area3D = null
var _hit_timers: Dictionary = {}


func _ready() -> void:
	if display_name == "Объект" or display_name == "":
		display_name = _default_name()
	super._ready()
	water = water_capacity
	armed = trap_armed
	_build()
	if block_kind == BlockKind.TROUGH:
		add_to_group("water_source")
	if block_kind == BlockKind.TRAP:
		add_to_group("trap")
	SurfaceTextures.apply_auto(self, 1.4, 0.6)


func _default_name() -> String:
	match block_kind:
		BlockKind.WALL:
			return "Стена"
		BlockKind.FENCE:
			return "Забор"
		BlockKind.DOOR:
			return "Дверь"
		BlockKind.STAIRS:
			return "Лестница"
		BlockKind.TROUGH:
			return "Бак с водой"
		BlockKind.TRAP:
			return "Ловушка"
	return "Постройка"


func _process(delta: float) -> void:
	if block_kind == BlockKind.TROUGH:
		_refill_water(delta)
	elif block_kind == BlockKind.TRAP:
		_update_trap(delta)


# ---------------------------------------------------------------- Взаимодействие

func can_interact() -> bool:
	return block_kind == BlockKind.DOOR or block_kind == BlockKind.TROUGH or block_kind == BlockKind.TRAP


func get_interaction_prompt(actor: Node = null) -> String:
	match block_kind:
		BlockKind.DOOR:
			return "ПКМ — %s дверь" % ("закрыть" if is_open else "открыть")
		BlockKind.TROUGH:
			var have: int = int(round(water))
			if have <= 0:
				return "Бак пуст — подождите, вода наберётся"
			return "ПКМ — напиться: Бак (%d%% воды)" % have
		BlockKind.TRAP:
			return "ПКМ — %s ловушку" % ("снять" if armed else "взвести")
	return ""


func _on_interact(actor: Node) -> void:
	match block_kind:
		BlockKind.DOOR:
			_toggle_door()
		BlockKind.TROUGH:
			_drink(actor)
		BlockKind.TRAP:
			_toggle_trap()


func _toggle_door() -> void:
	Audio.play(&"door_close" if is_open else &"door_open", -6.0, 0.05)
	is_open = not is_open
	if _pivot != null:
		var target: float = deg_to_rad(-95.0) if is_open else 0.0
		var tw: Tween = create_tween()
		tw.tween_property(_pivot, "rotation:y", target, 0.25)
	if _door_shape != null:
		_door_shape.set_deferred("disabled", is_open)


func _drink(actor: Node) -> void:
	if actor == null:
		return
	if water < 1.0:
		Events.action_failed.emit("В баке нет воды")
		return
	var needs_node: Variant = actor.get("needs")
	if needs_node == null:
		return
	needs_node.drink(restore_thirst)
	water = maxf(0.0, water - water_per_drink)
	Audio.play(&"drink", -6.0, 0.06)
	_update_water_visual()
	if actor.has_method("add_xp"):
		actor.add_xp(&"survival", 0.5)
	Events.notice.emit("Вы напились из бака")


func _toggle_trap() -> void:
	armed = not armed
	_update_trap_visual()
	Events.notice.emit("Ловушка %s" % ("взведена" if armed else "снята"))


func _refill_water(delta: float) -> void:
	if water >= water_capacity:
		return
	water = minf(water_capacity, water + water_refill_per_second * delta)
	_update_water_visual()


func _update_water_visual() -> void:
	if _water_mesh == null:
		return
	var ratio: float = clampf(water / maxf(1.0, water_capacity), 0.0, 1.0)
	_water_mesh.visible = ratio > 0.02
	_water_mesh.scale = Vector3(1.0, maxf(0.02, ratio), 1.0)


# ---------------------------------------------------------------- Ловушка

func _update_trap(delta: float) -> void:
	for key in _hit_timers.keys():
		var left: float = float(_hit_timers[key]) - delta
		if left <= 0.0:
			_hit_timers.erase(key)
		else:
			_hit_timers[key] = left
	if not armed or _area == null:
		return
	for body in _area.get_overlapping_bodies():
		if not (body is Node3D):
			continue
		var target: Node3D = body as Node3D
		var id: int = target.get_instance_id()
		if _hit_timers.has(id):
			continue
		_hit_timers[id] = trap_cooldown
		_hit_target(target)


func _hit_target(target: Node3D) -> void:
	if target.has_method("take_damage"):
		target.take_damage(trap_damage, null)
		if target.has_method("get_display_name"):
			Events.action_failed.emit("Ловушка: %s попался" % String(target.call("get_display_name")))
		return
	# Игрок: урон идёт через потребности.
	var needs_node: Variant = target.get("needs")
	if needs_node != null:
		needs_node.damage(trap_damage)
		Events.action_failed.emit("Вы попали в свою же ловушку на %d" % int(trap_damage))


func _update_trap_visual() -> void:
	if _trap_visual == null:
		return
	var mat: StandardMaterial3D = null
	var mi: MeshInstance3D = _trap_visual as MeshInstance3D
	if mi != null and mi.material_override is StandardMaterial3D:
		mat = mi.material_override as StandardMaterial3D
	if mat != null:
		mat.albedo_color = Color("#B23A2E") if armed else Color("#6B6B6B")


# ---------------------------------------------------------------- Постройка модели

func _build() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	match block_kind:
		BlockKind.WALL:
			_build_wall(visual)
		BlockKind.FENCE:
			_build_fence(visual)
		BlockKind.DOOR:
			_build_door(visual)
		BlockKind.STAIRS:
			_build_stairs(visual)
		BlockKind.TROUGH:
			_build_trough(visual)
		BlockKind.TRAP:
			_build_trap(visual)


func _build_wall(visual: Node3D) -> void:
	var w: float = block_width
	var h: float = block_height
	var d: float = block_depth
	# Основа — частокол из вертикальных брёвен.
	var count: int = maxi(3, int(round(w / 0.28)))
	var log_step: float = w / float(count)
	for i in range(count):
		var x: float = -w * 0.5 + log_step * (float(i) + 0.5)
		var height_var: float = h * (0.94 + 0.06 * float(i % 3))
		_add_cylinder(visual, Vector3(x, height_var * 0.5, 0.0), log_step * 0.42, height_var,
			Color("#8B5A2B") if i % 2 == 0 else Color("#7A4B22"), 6)
	# Поперечные перекладины.
	_add_box(visual, Vector3(0.0, h * 0.32, d * 0.5), Vector3(w, 0.14, 0.08), Color("#5E3B1E"))
	_add_box(visual, Vector3(0.0, h * 0.72, d * 0.5), Vector3(w, 0.14, 0.08), Color("#5E3B1E"))
	_add_collision_box(Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, maxf(0.3, d)))


func _build_fence(visual: Node3D) -> void:
	var w: float = block_width
	var h: float = 1.2
	var n: int = maxi(3, int(round(w / 0.5)))
	var step: float = w / float(n)
	for i in range(n):
		var x: float = -w * 0.5 + step * (float(i) + 0.5)
		_add_box(visual, Vector3(x, h * 0.5, 0.0), Vector3(0.1, h, 0.1), Color("#7A4B22"))
	_add_box(visual, Vector3(0.0, h * 0.75, 0.0), Vector3(w, 0.1, 0.06), Color("#8B5A2B"))
	_add_box(visual, Vector3(0.0, h * 0.4, 0.0), Vector3(w, 0.1, 0.06), Color("#8B5A2B"))
	_add_collision_box(Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, 0.22))


func _build_door(visual: Node3D) -> void:
	var w: float = 1.3
	var h: float = 1.9
	# Косяк (неподвижный).
	_add_box(visual, Vector3(-w * 0.5 - 0.09, h * 0.5, 0.0), Vector3(0.18, h, 0.24), Color("#5E3B1E"))
	_add_box(visual, Vector3(w * 0.5 + 0.09, h * 0.5, 0.0), Vector3(0.18, h, 0.24), Color("#5E3B1E"))
	_add_box(visual, Vector3(0.0, h + 0.09, 0.0), Vector3(w + 0.36, 0.18, 0.24), Color("#5E3B1E"))
	# Петли слева, полотно вращается вокруг них.
	_pivot = Node3D.new()
	_pivot.name = "DoorPivot"
	_pivot.position = Vector3(-w * 0.5, 0.0, 0.0)
	visual.add_child(_pivot)
	_add_box(_pivot, Vector3(w * 0.5, h * 0.5, 0.0), Vector3(w, h, 0.1), Color("#8B5A2B"))
	for i in range(3):
		_add_box(_pivot, Vector3(w * 0.5, 0.35 + float(i) * 0.6, 0.06), Vector3(w * 0.9, 0.1, 0.04), Color("#5E3B1E"))
	# Ручка.
	_add_box(_pivot, Vector3(w * 0.9, h * 0.5, 0.08), Vector3(0.08, 0.24, 0.08), Color("#3A2A20"))

	# Коллизия полотна — отдельным узлом, чтобы её можно было отключать.
	_door_shape = CollisionShape3D.new()
	_door_shape.name = "DoorShape"
	var shape: BoxShape3D = BoxShape3D.new()
	shape.size = Vector3(w, h, 0.16)
	_door_shape.shape = shape
	_door_shape.position = Vector3(0.0, h * 0.5, 0.0)
	add_child(_door_shape)
	# Косяки — всегда твёрдые.
	_add_collision_box(Vector3(-w * 0.5 - 0.09, h * 0.5, 0.0), Vector3(0.2, h, 0.26))
	_add_collision_box(Vector3(w * 0.5 + 0.09, h * 0.5, 0.0), Vector3(0.2, h, 0.26))


func _build_stairs(visual: Node3D) -> void:
	var rise: float = stairs_rise
	var run: float = stairs_run
	var steps: int = maxi(2, stairs_steps)
	var step_h: float = rise / float(steps)
	var step_d: float = run / float(steps)
	var w: float = minf(block_width, 1.8)
	for i in range(steps):
		var y: float = step_h * (float(i) + 0.5)
		var z: float = -run * 0.5 + step_d * (float(i) + 0.5)
		_add_box(visual, Vector3(0.0, y, z), Vector3(w, step_h, step_d), Color("#8B5A2B"))
	# Перила: два бруса, идущих вдоль склона на высоте пояса.
	var slope: float = -rad_to_deg(atan2(rise, run))
	var rail_len: float = sqrt(rise * rise + run * run)
	var rail_y: float = rise * 0.5 + 0.75
	for side in [-1.0, 1.0]:
		var rail: MeshInstance3D = _add_box(
			visual,
			Vector3(side * (w * 0.5 - 0.06), rail_y, 0.0),
			Vector3(0.08, 0.08, rail_len),
			Color("#5E3B1E")
		)
		rail.rotation_degrees = Vector3(slope, 0.0, 0.0)
		# Стойки под перила — в начале и в конце.
		_add_box(visual, Vector3(side * (w * 0.5 - 0.06), 0.4, -run * 0.45), Vector3(0.08, 0.8, 0.08), Color("#5E3B1E"))
		_add_box(visual, Vector3(side * (w * 0.5 - 0.06), rise - 0.35, run * 0.45), Vector3(0.08, 0.8, 0.08), Color("#5E3B1E"))
	# Скрытый пандус: по нему персонаж въезжает наверх плавно.
	var ramp: CollisionShape3D = CollisionShape3D.new()
	ramp.name = "RampShape"
	var shape: BoxShape3D = BoxShape3D.new()
	var length: float = sqrt(rise * rise + run * run)
	shape.size = Vector3(w, 0.3, length)
	ramp.shape = shape
	ramp.position = Vector3(0.0, rise * 0.5 - 0.12, 0.0)
	ramp.rotation_degrees = Vector3(-rad_to_deg(atan2(rise, run)), 0.0, 0.0)
	add_child(ramp)


func _build_trough(visual: Node3D) -> void:
	var w: float = minf(block_width, 1.8)
	var h: float = 1.0
	var d: float = 1.1
	# Корпус-корыто.
	_add_box(visual, Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, d), Color("#7A4B22"))
	_add_box(visual, Vector3(0.0, h - 0.06, 0.0), Vector3(w - 0.16, 0.12, d - 0.16), Color("#2A2A2A"))
	# Обручи.
	_add_box(visual, Vector3(0.0, h * 0.25, 0.0), Vector3(w + 0.04, 0.1, d + 0.04), Color("#5E3B1E"))
	_add_box(visual, Vector3(0.0, h * 0.75, 0.0), Vector3(w + 0.04, 0.1, d + 0.04), Color("#5E3B1E"))
	# Опоры.
	_add_box(visual, Vector3(-w * 0.36, 0.1, 0.0), Vector3(0.16, 0.2, d + 0.2), Color("#5E3B1E"))
	_add_box(visual, Vector3(w * 0.36, 0.1, 0.0), Vector3(0.16, 0.2, d + 0.2), Color("#5E3B1E"))

	# Вода внутри: плоский диск, который сжимается по мере расхода.
	_water_mesh = MeshInstance3D.new()
	_water_mesh.name = "Water"
	var disc: CylinderMesh = CylinderMesh.new()
	disc.top_radius = w * 0.42
	disc.bottom_radius = w * 0.42
	disc.height = 0.28
	disc.radial_segments = 16
	disc.rings = 1
	_water_mesh.mesh = disc
	var water_mat: StandardMaterial3D = StandardMaterial3D.new()
	water_mat.albedo_color = Color(0.34, 0.65, 0.88, 0.85)
	water_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	SurfaceTextures.make_matte(water_mat)
	_water_mesh.material_override = water_mat
	_water_mesh.position = Vector3(0.0, h - 0.18, 0.0)
	visual.add_child(_water_mesh)
	_update_water_visual()

	_add_collision_box(Vector3(0.0, h * 0.5, 0.0), Vector3(w, h, d))


func _build_trap(visual: Node3D) -> void:
	var w: float = minf(block_width, 1.8)
	# Основание.
	_add_box(visual, Vector3(0.0, 0.04, 0.0), Vector3(w, 0.08, w), Color("#4A3A2A"))
	# Шипы.
	var spikes: int = 3
	for ix in range(spikes):
		for iz in range(spikes):
			var x: float = -w * 0.32 + (w * 0.64) * float(ix) / float(spikes - 1)
			var z: float = -w * 0.32 + (w * 0.64) * float(iz) / float(spikes - 1)
			var mi: MeshInstance3D = MeshInstance3D.new()
			var cone: CylinderMesh = CylinderMesh.new()
			cone.top_radius = 0.0
			cone.bottom_radius = 0.07
			cone.height = 0.34
			cone.radial_segments = 6
			cone.rings = 1
			mi.mesh = cone
			mi.position = Vector3(x, 0.2, z)
			visual.add_child(mi)
	# Цветной «язычок» — по нему видно, взведена ли ловушка.
	var flag: MeshInstance3D = MeshInstance3D.new()
	var flag_mesh: BoxMesh = BoxMesh.new()
	flag_mesh.size = Vector3(0.3, 0.06, 0.3)
	flag.mesh = flag_mesh
	var flag_mat: StandardMaterial3D = StandardMaterial3D.new()
	flag_mat.albedo_color = Color("#B23A2E")
	SurfaceTextures.make_matte(flag_mat)
	flag.material_override = flag_mat
	flag.position = Vector3(0.0, 0.1, 0.0)
	visual.add_child(flag)
	_trap_visual = flag

	_add_collision_box(Vector3(0.0, 0.05, 0.0), Vector3(w, 0.1, w))

	_area = Area3D.new()
	_area.name = "TrapArea"
	var area_shape: CollisionShape3D = CollisionShape3D.new()
	var box: BoxShape3D = BoxShape3D.new()
	box.size = Vector3(w, 0.9, w)
	area_shape.shape = box
	area_shape.position = Vector3(0.0, 0.45, 0.0)
	_area.add_child(area_shape)
	_area.collision_layer = 0
	_area.collision_mask = 1
	_area.monitorable = false
	add_child(_area)
	_update_trap_visual()


# ---------------------------------------------------------------- Мелкие помощники

func _mat(color: Color) -> StandardMaterial3D:
	var m: StandardMaterial3D = StandardMaterial3D.new()
	m.albedo_color = color
	SurfaceTextures.make_matte(m)
	return m


func _add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color)
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_cylinder(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color, segments: int = 6) -> MeshInstance3D:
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


# ---------------------------------------------------------------- Сохранение

func get_save_data() -> Dictionary:
	return {
		"block_kind": block_kind,
		"open": is_open,
		"water": water,
		"armed": armed,
	}


func load_save_data(data: Dictionary) -> void:
	if data.has("block_kind"):
		block_kind = int(data["block_kind"])
	if data.has("open"):
		is_open = bool(data["open"])
		if _pivot != null:
			_pivot.rotation.y = deg_to_rad(-95.0) if is_open else 0.0
		if _door_shape != null:
			_door_shape.set_deferred("disabled", is_open)
	if data.has("water"):
		water = clampf(float(data["water"]), 0.0, water_capacity)
		_update_water_visual()
	if data.has("armed"):
		armed = bool(data["armed"])
		_update_trap_visual()
