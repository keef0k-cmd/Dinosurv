class_name FishingSpot
extends Interactable

const CAST_TIME: float = 2.2
const COOLDOWN: float = 5.0
const BASE_CHANCE: float = 0.45
const NIGHT_BONUS: float = 0.08
const FISH_XP: float = 3.5
const SPECIES: Array = [
	{"id": &"fish_perch", "weight": 55},
	{"id": &"fish_carp", "weight": 30},
	{"id": &"fish_pike", "weight": 15},
]

var _timer: float = -1.0
var _cooldown: float = 0.0
var _angler: Node = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	if display_name == "Объект":
		display_name = "Рыбное место"
	super._ready()
	_build_visual()
	_rng.randomize()
	set_process(false)


func _build_visual() -> void:
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	add_child(visual)
	var mesh_instance: MeshInstance3D = MeshInstance3D.new()
	mesh_instance.name = "SpotMesh"
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = 1.1
	mesh.bottom_radius = 1.1
	mesh.height = 0.06
	mesh_instance.mesh = mesh
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.18, 0.48, 0.52, 0.55)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat = SurfaceTextures.make_matte(mat)
	mesh_instance.material_override = mat
	mesh_instance.position = Vector3(0.0, 0.03, 0.0)
	visual.add_child(mesh_instance)
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "SpotShape"
	var cylinder: CylinderShape3D = CylinderShape3D.new()
	cylinder.radius = 1.1
	cylinder.height = 0.4
	shape.shape = cylinder
	add_child(shape)


func can_interact() -> bool:
	return true


func get_interaction_prompt(actor: Node = null) -> String:
	var inv: Variant = actor.get("inventory") if actor != null else null
	if inv == null or not inv.has_tool(&"rod"):
		return "Нужна удочка"
	if _timer >= 0.0:
		return "Ждём поклёвки…"
	if _cooldown > 0.0:
		return "Рыба ушла — подождите"
	return "ПКМ — забросить удочку"


func _on_interact(actor: Node) -> void:
	if actor == null or actor.get("inventory") == null:
		return
	if not actor.inventory.has_tool(&"rod"):
		Events.notice.emit("Нужна удочка")
		return
	if _timer >= 0.0 or _cooldown > 0.0:
		return
	_angler = actor
	_timer = CAST_TIME
	set_process(true)
	Events.notice.emit("Заброшена удочка…")


func _process(delta: float) -> void:
	_cooldown = maxf(0.0, _cooldown - delta)
	if _timer < 0.0:
		if _cooldown <= 0.0:
			set_process(false)
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = -1.0
	_resolve()
	if _timer < 0.0 and _cooldown <= 0.0:
		set_process(false)


func _resolve() -> void:
	if _angler == null or not is_instance_valid(_angler):
		_cooldown = COOLDOWN
		_angler = null
		return
	var chance: float = BASE_CHANCE + float(_angler.get_modifier_total("catch_chance"))
	if WorldClock.is_night():
		chance += NIGHT_BONUS
	chance = clampf(chance, 0.05, 0.95)
	if _rng.randf() > chance:
		Events.notice.emit("Пусто — рыба не клюнула")
		_cooldown = COOLDOWN * 0.5
		_angler = null
		return
	var species_id: StringName = _pick_species()
	var amount: int = 2 if _rng.randf() < 0.15 else 1
	_angler.inventory.add_item(species_id, amount)
	_angler.add_xp(&"fishing", FISH_XP)
	Events.notice.emit("Поймано: %s ×%d" % [ItemDB.get_item_name(species_id), amount])
	_cooldown = COOLDOWN
	_angler = null


func _pick_species() -> StringName:
	var roll: int = _rng.randi_range(1, 100)
	var total: int = 0
	for entry in SPECIES:
		total += int(entry.get("weight", 0))
		if roll <= total:
			return entry.get("id", &"fish_perch") as StringName
	return SPECIES[SPECIES.size() - 1].get("id", &"fish_perch") as StringName
