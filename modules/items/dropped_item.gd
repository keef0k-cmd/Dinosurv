extends Node3D
## Предмет, выброшенный в мир: билборд-иконка по UiTheme.item_icon, группа items.
## Подбирается игроком (try_pickup), через life_time секунд исчезает сам.

var item_id: StringName = &""
var count: int = 1
var data: Dictionary = {}
var life_time: float = 180.0
var pickup_radius: float = 2.2
var pickup_delay: float = 0.3

var _age: float = 0.0
var _visual: Node3D = null


func setup(p_item_id: StringName, p_count: int, p_data: Dictionary = {}) -> void:
	item_id = p_item_id
	count = maxi(p_count, 1)
	data = p_data.duplicate(true)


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


func _process(delta: float) -> void:
	_age += delta
	life_time -= delta
	if life_time <= 0.0:
		queue_free()


func try_pickup(player: Node) -> bool:
	if is_queued_for_deletion():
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
	queue_free()
	return true
