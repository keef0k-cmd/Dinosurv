extends Node3D
const POOL_LIMIT: int = 24
static var _pool: Array[Node3D] = []
var shooter: Node3D
var direction: Vector3 = Vector3.FORWARD
var damage: float = 10.0
var speed: float = 24.0
var lifetime: float = 1.6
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


func reactivate(p_shooter: Node3D, p_direction: Vector3, p_damage: float, p_speed: float, p_lifetime: float) -> void:
	shooter = p_shooter
	direction = p_direction
	damage = p_damage
	speed = p_speed
	lifetime = p_lifetime
	_age = 0.0
	_released = false
	visible = true
	set_physics_process(true)
	if _visual != null and is_instance_valid(_visual) and direction.length_squared() > 0.0001:
		_visual.basis = Basis.looking_at(direction, Vector3.UP)


func release() -> void:
	if _released:
		return
	_released = true
	set_physics_process(false)
	visible = false
	if _pool.size() < POOL_LIMIT:
		_pool.append(self)
	else:
		queue_free()


func _exit_tree() -> void:
	_pool.erase(self)


func _ready() -> void:
	if _visual != null and is_instance_valid(_visual):
		return
	var visual := Node3D.new()
	_visual = visual
	add_child(visual)
	if direction.length_squared() > 0.0001:
		visual.basis = Basis.looking_at(direction, Vector3.UP)
	var shaft_mat := StandardMaterial3D.new()
	shaft_mat.albedo_color = Color("#8a6a42")
	SurfaceTextures.make_matte(shaft_mat)
	var tip_mat := StandardMaterial3D.new()
	tip_mat.albedo_color = Color("#9a9a9a")
	SurfaceTextures.make_matte(tip_mat)
	var shaft := MeshInstance3D.new()
	var shaft_mesh := CylinderMesh.new()
	shaft_mesh.top_radius = 0.011
	shaft_mesh.bottom_radius = 0.011
	shaft_mesh.height = 0.5
	shaft_mesh.radial_segments = 6
	shaft.mesh = shaft_mesh
	shaft.material_override = shaft_mat
	shaft.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	visual.add_child(shaft)
	var tip := MeshInstance3D.new()
	var tip_mesh := CylinderMesh.new()
	tip_mesh.top_radius = 0.0005
	tip_mesh.bottom_radius = 0.022
	tip_mesh.height = 0.08
	tip_mesh.radial_segments = 6
	tip.mesh = tip_mesh
	tip.material_override = tip_mat
	tip.position = Vector3(0.0, 0.0, -0.29)
	tip.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	visual.add_child(tip)


func _physics_process(delta: float) -> void:
	if shooter == null or not is_instance_valid(shooter) or direction.length_squared() < 0.0001:
		release()
		return
	_age += delta
	if _age > lifetime:
		release()
		return
	var from: Vector3 = global_position
	var to: Vector3 = from + direction.normalized() * speed * delta
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [shooter.get_rid()]
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty() and _age > 0.08:
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method("take_damage"):
			collider.take_damage(damage, shooter)
			Audio.play(&"arrow_hit", -6.0, 0.1)
		release()
		return
	global_position = to
