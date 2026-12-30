extends Node3D
## Гнездо динозавра (этап 44.2): яйца — ресурс «яйцо», сбор автоподбором игрока
## (группа "items" + try_pickup), респавн яиц через respawn_seconds (300 с).
## Охрана у хищников: _has_guard() — самец того же вида в радиусе 25 м.

const DINO_EGGS_PATH: String = "res://data/dinosaurs/dino_eggs.gd"
const NEST_GROUP: String = "dino_nest"
const ITEMS_GROUP: String = "items"
const DINO_GROUP: String = "dinosaur"
const EGG_SHELL_COLOR: Color = Color("#EADFC8")
const EGG_RADIUS: float = 0.12
const EGG_RING_RADIUS: float = 0.25
const EGG_BASE_Y: float = 0.12

var type_id: String = "herbivore"
var species: String = ""
var eggs_max: int = 2
var eggs_left: int = 2
var respawn_seconds: float = 300.0
var pickup_radius: float = 2.0
var pickup_delay: float = 0.4
var guard: Node3D = null

var _timer: float = 0.0
var _age: float = 0.0
var _egg_visuals: Array = []
var _visual_built: bool = false
var _egg_item_id: StringName = &"egg"
var _guard_radius: float = 25.0


func setup(p_type_id: String, p_species: String, p_eggs_max: int, p_eggs_left: int = -1, p_respawn_seconds: float = -1.0, p_timer: float = 0.0) -> void:
	type_id = p_type_id
	species = p_species
	eggs_max = maxi(1, p_eggs_max)
	eggs_left = eggs_max if p_eggs_left < 0 else clampi(p_eggs_left, 0, eggs_max)
	if p_respawn_seconds > 0.0:
		respawn_seconds = p_respawn_seconds
	_timer = maxf(0.0, p_timer)
	if eggs_left < eggs_max and _timer <= 0.0:
		_timer = respawn_seconds


func _ready() -> void:
	add_to_group(NEST_GROUP)
	add_to_group(ITEMS_GROUP)
	_load_data_consts()
	_build_visual()
	_update_visual()


func _load_data_consts() -> void:
	if not ResourceLoader.exists(DINO_EGGS_PATH):
		return
	var s: Script = load(DINO_EGGS_PATH) as Script
	if s == null:
		return
	var c: Dictionary = s.get_script_constant_map()
	_egg_item_id = StringName(String(c.get("EGG_ITEM_ID", String(_egg_item_id))))
	pickup_radius = float(c.get("PICKUP_RADIUS", pickup_radius))
	pickup_delay = float(c.get("PICKUP_DELAY", pickup_delay))
	_guard_radius = float(c.get("GUARD_RADIUS", _guard_radius))


func _build_visual() -> void:
	if _visual_built:
		return
	_visual_built = true
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = EGG_SHELL_COLOR
	SurfaceTextures.make_matte(mat)
	for i in range(eggs_max):
		var mi: MeshInstance3D = MeshInstance3D.new()
		mi.name = "Egg%d" % i
		var mesh: SphereMesh = SphereMesh.new()
		mesh.radius = EGG_RADIUS
		mesh.height = EGG_RADIUS * 2.4
		mesh.radial_segments = 10
		mesh.rings = 5
		mi.mesh = mesh
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var ang: float = TAU * float(i) / float(maxi(1, eggs_max)) + 0.4
		mi.position = Vector3(cos(ang) * EGG_RING_RADIUS, EGG_BASE_Y, sin(ang) * EGG_RING_RADIUS)
		add_child(mi)
		_egg_visuals.append(mi)


func _update_visual() -> void:
	for i in range(_egg_visuals.size()):
		var mi: MeshInstance3D = _egg_visuals[i] as MeshInstance3D
		if mi != null and is_instance_valid(mi):
			mi.visible = i < eggs_left


func collect(player: Node) -> bool:
	if eggs_left <= 0:
		return false
	if player == null or not is_instance_valid(player):
		return false
	var inv: Variant = player.get("inventory")
	if inv == null or not (inv is InventoryComponent):
		return false
	var inventory: InventoryComponent = inv as InventoryComponent
	if not inventory.can_add(_egg_item_id, 1):
		return false
	if not inventory.add_item(_egg_item_id, 1):
		return false
	eggs_left -= 1
	if _timer <= 0.0:
		_timer = respawn_seconds
	_update_visual()
	if eggs_left <= 0:
		print("DinoNest: яйца собраны (%s), респавн через %.0f с" % [species, respawn_seconds])
	return true


func try_pickup(player: Node) -> bool:
	if _age < pickup_delay:
		return false
	return collect(player)


func _process(delta: float) -> void:
	_age += delta
	if eggs_left >= eggs_max:
		_timer = 0.0
		return
	_timer -= delta
	if _timer <= 0.0:
		eggs_left = eggs_max
		_timer = 0.0
		_update_visual()
		print("DinoNest: яйца восстановлены (%s, %d)" % [species, eggs_left])


func _has_guard() -> bool:
	var gp: Vector3 = global_position if is_inside_tree() else position
	if guard != null and is_instance_valid(guard) and guard.is_inside_tree():
		if guard.global_position.distance_to(gp) <= _guard_radius:
			return true
	if get_tree() == null:
		return false
	for node in get_tree().get_nodes_in_group(DINO_GROUP):
		if node == null or not is_instance_valid(node) or node.is_queued_for_deletion():
			continue
		if not (node is Node3D):
			continue
		var sp_v: Variant = node.get("species")
		if sp_v == null or String(sp_v) != species:
			continue
		if (node as Node3D).global_position.distance_to(gp) <= _guard_radius:
			return true
	return false
