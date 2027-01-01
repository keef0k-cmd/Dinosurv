extends Node3D
## Предмет, выброшенный в мир: билборд-иконка по UiTheme.item_icon, группа items.
## Подбирается игроком (try_pickup), через life_time секунд исчезает сам.

const POOL_LIMIT: int = 32
const LIFE_TIME_DEFAULT: float = 180.0
static var _pool: Array[Node3D] = []

var item_id: StringName = &""
var count: int = 1
var data: Dictionary = {}
var life_time: float = LIFE_TIME_DEFAULT
var pickup_radius: float = 2.2
var pickup_delay: float = 0.3

var _age: float = 0.0
var _visual: Node3D = null
var _released: bool = false


static func acquire() -> Node3D:
	while not _pool.is_empty():
		var cand: Node3D = _pool.pop_back() as Node3D
		if cand == null or not is_instance_valid(cand) or cand.is_queued_for_deletion():
			continue
		return cand
	return null


func setup(p_item_id: StringName, p_count: int, p_data: Dictionary = {}) -> void:
	item_id = p_item_id
	count = maxi(p_count, 1)
	data = p_data.duplicate(true)


func reactivate(p_item_id: StringName, p_count: int, p_data: Dictionary = {}) -> void:
	setup(p_item_id, p_count, p_data)
	_age = 0.0
	life_time = LIFE_TIME_DEFAULT
	_released = false
	visible = true
	set_process(true)
	add_to_group("items")
	_refresh_visual()


func add_count(amount: int) -> void:
	if amount <= 0:
		return
	count += amount
	life_time = LIFE_TIME_DEFAULT
	_age = 0.0
	_refresh_visual()


func release() -> void:
	if _released:
		return
	_released = true
	set_process(false)
	visible = false
	remove_from_group("items")
	if _pool.size() < POOL_LIMIT:
		_pool.append(self)
	else:
		queue_free()


func _exit_tree() -> void:
	_pool.erase(self)


func _ready() -> void:
	add_to_group("items")
	_build_visual()


func _build_visual() -> void:
	if _visual != null and is_instance_valid(_visual):
		return
	_visual = Node3D.new()
	_visual.name = "Visual"
	add_child(_visual)
	var sprite: Sprite3D = Sprite3D.new()
	sprite.name = "Icon"
	sprite.texture = UiTheme.item_icon(String(item_id))
	sprite.pixel_size = 0.014
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.double_sided = true
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_visual.add_child(sprite)
	if count > 1:
		var label: Label3D = Label3D.new()
		label.name = "CountLabel"
		label.text = "×%d" % count
		label.font_size = 48
		label.pixel_size = 0.008
		label.outline_size = 14
		label.outline_modulate = Color(0.08, 0.06, 0.04)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = Vector3(0.0, -0.55, 0.0)
		_visual.add_child(label)


func _refresh_visual() -> void:
	if _visual == null or not is_instance_valid(_visual):
		_build_visual()
		return
	var sprite: Sprite3D = _visual.get_node_or_null("Icon") as Sprite3D
	if sprite != null:
		sprite.texture = UiTheme.item_icon(String(item_id))
	var label: Label3D = _visual.get_node_or_null("CountLabel") as Label3D
	if count > 1:
		if label == null:
			label = Label3D.new()
			label.name = "CountLabel"
			label.font_size = 48
			label.pixel_size = 0.008
			label.outline_size = 14
			label.outline_modulate = Color(0.08, 0.06, 0.04)
			label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			label.position = Vector3(0.0, -0.55, 0.0)
			_visual.add_child(label)
		label.visible = true
		label.text = "×%d" % count
	elif label != null:
		label.visible = false


func _process(delta: float) -> void:
	_age += delta
	life_time -= delta
	if life_time <= 0.0:
		release()


func try_pickup(player: Node) -> bool:
	if is_queued_for_deletion() or _released:
		return false
	if _age < pickup_delay:
		return false
	if player == null or not is_instance_valid(player):
		return false
	var inv: InventoryComponent = player.get("inventory") as InventoryComponent
	if inv == null:
		return false
	if not inv.can_add(item_id, count, data):
		return false
	if not inv.add_item(item_id, count, data):
		return false
	release()
	return true
