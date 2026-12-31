extends Node

const CAVE_GROUP: String = "cave_root"
const CAVE_ROOT_NAME: String = "CaveRoot"
const ENTRANCE_RADIUS: float = 1.6
const INTERIOR_HALF: float = 6.0
const INTERIOR_WALL: float = 4.0
const FLOOR_THICK: float = 0.5
const INTERIOR_SPAWN_OFFSET: Vector3 = Vector3(0.0, 0.75, 0.0)
const EXIT_OFFSET: Vector3 = Vector3(0.0, 1.0, 1.5)
const MIN_ENTRANCE_HEIGHT: float = 10.0
const STONE_ROCKS: int = 8
const LORE_OBJECT_SCRIPT: Script = preload("res://modules/caves/cave_lore_object.gd")

var _built: bool = false
var _inside: bool = false
var _entrance: Vector3 = Vector3.ZERO
var _return_pos: Vector3 = Vector3.ZERO
var _cave_root: Node3D = null
var _pending_inside: bool = false
var _pending_return: Vector3 = Vector3.ZERO
var _has_pending_return: bool = false
var _scene_id: int = 0
var _pending_tp: bool = false
var _enter_cd_ms: int = 0
var _build_started: bool = false
var _build_step: int = 0
var _build_seq: int = 0
const ENTER_COOLDOWN_MS: int = 600


func _ready() -> void:
	if Events.has_signal("game_loaded"):
		Events.game_loaded.connect(_on_game_loaded)
	print("CaveManager: пещеры — вход в скалах, интерьер выше уровня моря")


func _process(_delta: float) -> void:
	if get_tree() == null:
		return
	if _pending_tp:
		_try_apply_pending_teleport()
	if _scene_id != 0 and _scene_changed():
		_clear_root()
		_built = false
		_build_started = false
		_build_step = 0
		_build_seq += 1
		_inside = false
		_scene_id = 0
	if not _built and get_tree().current_scene != null:
		_build()


func reset_for_new_world() -> void:
	_inside = false
	_return_pos = Vector3.ZERO
	_pending_return = Vector3.ZERO
	_has_pending_return = false
	_pending_inside = false
	_pending_tp = false
	_enter_cd_ms = 0
	_built = false
	_build_started = false
	_build_step = 0
	_build_seq += 1
	_clear_root()
	_scene_id = 0
	set_process(true)


func is_root_valid() -> bool:
	return _is_root_valid()


func _scene_changed() -> bool:
	if get_tree() == null:
		return false
	var scene: Node = get_tree().current_scene
	if scene == null:
		return false
	return scene.get_instance_id() != _scene_id


func _is_root_valid() -> bool:
	if _cave_root == null:
		return false
	if not is_instance_valid(_cave_root):
		_cave_root = null
		return false
	if not _cave_root.is_inside_tree():
		_cave_root = null
		return false
	return true


func _on_game_loaded(_slot: int) -> void:
	_clear_root()
	_built = false
	_build_started = false
	_build_step = 0
	_build_seq += 1
	_scene_id = 0
	set_process(true)
	if _pending_inside:
		if _has_pending_return:
			_return_pos = _pending_return
			_has_pending_return = false
		_inside = true


func _build() -> void:
	if get_tree() == null:
		return
	var scene: Node = get_tree().current_scene
	if scene == null:
		return
	if _build_started:
		return
	_build_started = true
	_build_seq += 1
	_build_step = 0
	_clear_root()
	_run_build_steps(_build_seq)


func _run_build_steps(seq: int) -> void:
	while is_inside_tree():
		var tree: SceneTree = get_tree()
		if tree == null:
			_build_started = false
			_build_step = 0
			return
		if seq != _build_seq:
			_build_started = false
			_build_step = 0
			return
		match _build_step:
			0:
				_entrance = _pick_entrance()
				if seq != _build_seq:
					_build_started = false
					_build_step = 0
					return
				_build_step = 1
				await tree.process_frame
			1:
				var scene: Node = tree.current_scene
				if scene == null:
					_build_started = false
					_build_step = 0
					return
				_cave_root = Node3D.new()
				_cave_root.name = CAVE_ROOT_NAME
				_cave_root.add_to_group(CAVE_GROUP)
				scene.add_child(_cave_root)
				_scene_id = scene.get_instance_id()
				_build_entrance(_cave_root, _entrance)
				if seq != _build_seq:
					_build_started = false
					_build_step = 0
					return
				_build_step = 2
				await tree.process_frame
			2:
				if not _is_root_valid():
					_build_started = false
					_build_step = 0
					return
				_build_interior(_cave_root)
				if seq != _build_seq:
					_build_started = false
					_build_step = 0
					return
				_build_step = 3
				await tree.process_frame
			3:
				if seq != _build_seq:
					_build_started = false
					_build_step = 0
					return
				_build_step = 0
				_build_started = false
				_built = true
				if _pending_inside:
					_pending_inside = false
					_inside = true
					if _has_pending_return:
						_return_pos = _pending_return
						_has_pending_return = false
					_pending_tp = true
				return
			_:
				_build_step = 0
				_build_started = false
				_built = true
				return


func _clear_root() -> void:
	if get_tree() == null:
		_cave_root = null
		return
	for node in get_tree().get_nodes_in_group(CAVE_GROUP):
		if node != null and is_instance_valid(node):
			node.remove_from_group(CAVE_GROUP)
			var parent: Node = node.get_parent()
			if parent != null:
				parent.remove_child(node)
			node.queue_free()
	_cave_root = null


func _pick_entrance() -> Vector3:
	var center: Vector3 = Terrain.spawn_center
	var base_seed: int = Terrain.world_seed
	if base_seed == 0:
		base_seed = WorldGenConfig.DEFAULT_SEED
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = int(base_seed) + WorldGenConfig.CAVE_RNG_SALT
	var lo_arr: Array = [
		WorldGenConfig.CAVE_MIN_DIST,
		WorldGenConfig.CAVE_RING2_MIN,
		WorldGenConfig.CAVE_RING3_MIN,
		WorldGenConfig.CAVE_RING4_MIN,
	]
	var hi_arr: Array = [
		WorldGenConfig.CAVE_MAX_DIST,
		WorldGenConfig.CAVE_RING2_MAX,
		WorldGenConfig.CAVE_RING3_MAX,
		WorldGenConfig.CAVE_RING4_MAX,
	]
	var best_pos: Vector3 = Vector3.ZERO
	var best_h: float = -1000000.0
	var tall_pos: Vector3 = Vector3.ZERO
	var has_tall: bool = false
	for ring in range(lo_arr.size()):
		var lo: float = float(lo_arr[ring])
		var hi: float = float(hi_arr[ring])
		for _i in range(WorldGenConfig.CAVE_RING_SAMPLES):
			var ang: float = rng.randf_range(0.0, TAU)
			var dist: float = rng.randf_range(lo, hi)
			var x: float = center.x + cos(ang) * dist
			var z: float = center.z + sin(ang) * dist
			var h: float = Terrain.height_at(x, z)
			if h > best_h:
				best_h = h
				best_pos = Vector3(x, h, z)
			if h >= MIN_ENTRANCE_HEIGHT:
				if not has_tall:
					has_tall = true
					tall_pos = Vector3(x, h, z)
				if Terrain.biome_at(x, z) == "stone":
					return Vector3(x, h, z)
	if has_tall:
		return tall_pos
	return best_pos


func _make_stone_mat(color: Color) -> StandardMaterial3D:
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 1.0
	mat.metallic = 0.0
	mat.metallic_specular = 0.0
	SurfaceTextures.make_matte(mat)
	if not SurfaceTextures.apply_to_material(mat, "cave", 2.0, 2.0, 0.8, color.lightened(0.35)):
		SurfaceTextures.make_matte(mat)
	return mat


func _add_box_mesh(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_cyl_mesh(parent: Node3D, node_name: String, radius: float, height: float, pos: Vector3, mat: StandardMaterial3D) -> MeshInstance3D:
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = node_name
	var mesh: CylinderMesh = CylinderMesh.new()
	mesh.top_radius = radius * 0.7
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 1
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	return mi


func _add_static_box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3) -> StaticBody3D:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "Shape"
	var box: BoxShape3D = BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)
	return body


func _add_trigger(parent: Node3D, node_name: String, pos: Vector3, radius: float, callback: Callable) -> Area3D:
	var area: Area3D = Area3D.new()
	area.name = node_name
	area.position = pos
	area.monitoring = true
	area.monitorable = false
	area.collision_layer = 0
	area.collision_mask = 1
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "Shape"
	var sphere: SphereShape3D = SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	area.add_child(shape)
	area.body_entered.connect(callback)
	parent.add_child(area)
	return area


func _build_entrance(root: Node3D, pos: Vector3) -> void:
	var mat: StandardMaterial3D = _make_stone_mat(Color(0.22, 0.22, 0.24, 1.0))
	var mat_dark: StandardMaterial3D = _make_stone_mat(Color(0.12, 0.12, 0.13, 1.0))
	var entrance: Node3D = Node3D.new()
	entrance.name = "Entrance"
	entrance.position = pos
	root.add_child(entrance)
	_add_box_mesh(entrance, "ArchLeft", Vector3(1.2, 3.0, 1.6), Vector3(-1.4, 1.5, 0.0), mat)
	_add_box_mesh(entrance, "ArchRight", Vector3(1.2, 3.0, 1.6), Vector3(1.4, 1.5, 0.0), mat)
	_add_box_mesh(entrance, "ArchTop", Vector3(4.0, 0.9, 1.7), Vector3(0.0, 3.3, 0.0), mat_dark)
	_add_static_box(entrance, "BodyLeft", Vector3(1.2, 3.0, 1.6), Vector3(-1.4, 1.5, 0.0))
	_add_static_box(entrance, "BodyRight", Vector3(1.2, 3.0, 1.6), Vector3(1.4, 1.5, 0.0))
	_add_trigger(entrance, "EnterArea", Vector3(0.0, 1.0, 0.0), ENTRANCE_RADIUS, _on_entrance_body_entered)


func _build_interior(root: Node3D) -> void:
	var origin: Vector3 = WorldGenConfig.CAVE_INTERIOR_ORIGIN
	var mat_floor: StandardMaterial3D = _make_stone_mat(Color(0.18, 0.17, 0.16, 1.0))
	var mat_wall: StandardMaterial3D = _make_stone_mat(Color(0.13, 0.13, 0.14, 1.0))
	var mat_rock: StandardMaterial3D = _make_stone_mat(Color(0.24, 0.23, 0.22, 1.0))
	var interior: Node3D = Node3D.new()
	interior.name = "Interior"
	interior.position = origin
	root.add_child(interior)
	var half: float = INTERIOR_HALF
	var full: float = half * 2.0
	var wall_h: float = INTERIOR_WALL
	_add_box_mesh(interior, "Floor", Vector3(full, FLOOR_THICK, full), Vector3(0.0, -FLOOR_THICK * 0.5, 0.0), mat_floor)
	_add_static_box(interior, "FloorBody", Vector3(full, FLOOR_THICK, full), Vector3(0.0, -FLOOR_THICK * 0.5, 0.0))
	_add_box_mesh(interior, "WallN", Vector3(full, wall_h, 0.4), Vector3(0.0, wall_h * 0.5, -half), mat_wall)
	_add_box_mesh(interior, "WallS", Vector3(full, wall_h, 0.4), Vector3(0.0, wall_h * 0.5, half), mat_wall)
	_add_box_mesh(interior, "WallW", Vector3(0.4, wall_h, full), Vector3(-half, wall_h * 0.5, 0.0), mat_wall)
	_add_box_mesh(interior, "WallE", Vector3(0.4, wall_h, full), Vector3(half, wall_h * 0.5, 0.0), mat_wall)
	_add_static_box(interior, "WallNBody", Vector3(full, wall_h, 0.4), Vector3(0.0, wall_h * 0.5, -half))
	_add_static_box(interior, "WallSBody", Vector3(full, wall_h, 0.4), Vector3(0.0, wall_h * 0.5, half))
	_add_static_box(interior, "WallWBody", Vector3(0.4, wall_h, full), Vector3(-half, wall_h * 0.5, 0.0))
	_add_static_box(interior, "WallEBody", Vector3(0.4, wall_h, full), Vector3(half, wall_h * 0.5, 0.0))
	_add_box_mesh(interior, "Ceiling", Vector3(full, 0.4, full), Vector3(0.0, wall_h + 0.2, 0.0), mat_wall)
	var rock_points: Array = [
		Vector3(-3.6, 0.5, -3.2), Vector3(3.4, 0.45, -3.8), Vector3(-4.2, 0.6, 2.4),
		Vector3(3.9, 0.55, 3.1), Vector3(0.6, 0.5, -4.4), Vector3(-1.8, 0.45, 4.2),
		Vector3(4.4, 0.5, -0.8), Vector3(-0.4, 0.55, 3.4),
	]
	for i in range(mini(STONE_ROCKS, rock_points.size())):
		var rp: Vector3 = rock_points[i]
		_add_box_mesh(interior, "Rock%d" % i, Vector3(0.9, 1.0, 0.8), rp, mat_rock)
	var stal_points: Array = [Vector3(-2.8, 3.3, -2.4), Vector3(2.6, 3.2, 2.2), Vector3(1.2, 3.4, -3.0), Vector3(-1.6, 3.25, 2.8)]
	for i in range(stal_points.size()):
		var sp: Vector3 = stal_points[i]
		_add_cyl_mesh(interior, "Stalactite%d" % i, 0.28, 1.1, sp, mat_rock)
	_add_trigger(interior, "ExitArea", Vector3(0.0, 1.0, -half + 1.4), ENTRANCE_RADIUS, _on_exit_body_entered)
	_add_lore_object(interior, Vector3(-2.5, 0.3, 2.0), Vector3(1.2, 0.6, 1.2), Color(0.3, 0.2, 0.12, 1.0), "lore_1", "dig_site", "осмотреть раскопки", "DigSite")
	_add_lore_object(interior, Vector3(-half + 0.25, 1.8, 1.5), Vector3(0.15, 1.6, 2.4), Color(0.55, 0.38, 0.18, 1.0), "lore_2", "rock_art", "осмотреть живопись", "RockArt")
	_add_lore_object(interior, Vector3(half - 0.35, 1.4, 1.5), Vector3(0.15, 1.2, 1.0), Color(0.48, 0.33, 0.16, 1.0), "lore_3", "rock_art", "прикоснуться к стене", "TouchWall")
	_add_lore_object(interior, Vector3(-1.5, 1.2, half - 0.4), Vector3(0.8, 1.0, 0.15), Color(0.4, 0.28, 0.14, 1.0), "lore_4", "rock_art", "всмотреться", "Awakening")
	_add_omni_light(interior, "CaveLight1", Vector3(0.0, 2.1, -half + 1.4), 1.2, 5.5)
	_add_omni_light(interior, "CaveLight2", Vector3(-half + 1.6, 2.1, 1.5), 0.9, 5.0)
	_add_omni_light(interior, "CaveLight3", Vector3(half - 1.6, 2.1, 1.0), 0.8, 4.5)


func _add_omni_light(parent: Node3D, node_name: String, pos: Vector3, energy: float, light_range: float) -> OmniLight3D:
	var light: OmniLight3D = OmniLight3D.new()
	light.name = node_name
	light.position = pos
	light.light_color = Color(1.0, 0.72, 0.45)
	light.light_energy = energy
	light.omni_range = light_range
	light.omni_attenuation = 1.4
	light.shadow_enabled = false
	parent.add_child(light)
	return light


func _add_lore_object(parent: Node3D, pos: Vector3, size: Vector3, color: Color, card_id: String, kind: String, prompt_name: String, node_name: String) -> StaticBody3D:
	var body: StaticBody3D = LORE_OBJECT_SCRIPT.new()
	body.name = node_name
	body.position = pos
	body.set("card_id", card_id)
	body.set("kind", kind)
	body.set("prompt_name", prompt_name)
	var visual: Node3D = Node3D.new()
	visual.name = "Visual"
	body.add_child(visual)
	var mi: MeshInstance3D = MeshInstance3D.new()
	mi.name = "Mesh"
	var mesh: BoxMesh = BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _make_stone_mat(color)
	visual.add_child(mi)
	var shape: CollisionShape3D = CollisionShape3D.new()
	shape.name = "Shape"
	var box: BoxShape3D = BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)
	return body


func _on_entrance_body_entered(body: Node) -> void:
	if body == null or not is_instance_valid(body):
		return
	if not body.is_in_group("player"):
		return
	if _inside:
		return
	if Time.get_ticks_msec() < _enter_cd_ms:
		return
	enter_cave()


func _on_exit_body_entered(body: Node) -> void:
	if body == null or not is_instance_valid(body):
		return
	if not body.is_in_group("player"):
		return
	if not _inside:
		return
	exit_cave()


func _find_player() -> Node3D:
	if get_tree() == null:
		return null
	var nodes: Array = get_tree().get_nodes_in_group("player")
	for node in nodes:
		if node != null and is_instance_valid(node) and node is Node3D:
			return node as Node3D
	return null


func _try_apply_pending_teleport() -> void:
	if not _pending_inside:
		_pending_tp = false
		return
	var player: Node3D = _find_player()
	if player == null:
		return
	_pending_tp = false
	_pending_inside = false
	_inside = true
	_return_pos = _return_point()
	_teleport_player(player, _interior_spawn_point())


func _teleport_player(player: Node3D, pos: Vector3) -> void:
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	player.global_position = pos
	if player.has_method("reset_physics_interpolation"):
		player.call("reset_physics_interpolation")


func _interior_spawn_point() -> Vector3:
	return WorldGenConfig.CAVE_INTERIOR_ORIGIN + INTERIOR_SPAWN_OFFSET


func _return_point() -> Vector3:
	if _return_pos.length() > 0.01:
		return _return_pos
	return _entrance + EXIT_OFFSET


func enter_cave() -> bool:
	if not _built:
		return false
	if _inside:
		return false
	var player: Node3D = _find_player()
	if player == null:
		return false
	_return_pos = player.global_position
	_teleport_player(player, _interior_spawn_point())
	_inside = true
	_enter_cd_ms = Time.get_ticks_msec() + ENTER_COOLDOWN_MS
	return true


func exit_cave() -> bool:
	if not _inside:
		return false
	var player: Node3D = _find_player()
	if player == null:
		return false
	_teleport_player(player, _return_point())
	_inside = false
	_enter_cd_ms = Time.get_ticks_msec() + ENTER_COOLDOWN_MS
	return true


func is_inside_cave(pos: Vector3) -> bool:
	var origin: Vector3 = WorldGenConfig.CAVE_INTERIOR_ORIGIN
	var half: float = WorldGenConfig.CAVE_BOX_HALF
	if absf(pos.x - origin.x) > half:
		return false
	if absf(pos.z - origin.z) > half:
		return false
	if pos.y < origin.y - 1.0:
		return false
	if pos.y > origin.y + 5.0:
		return false
	return true


func get_entrance_pos() -> Vector3:
	return _entrance


func is_built() -> bool:
	return _built


func is_inside() -> bool:
	return _inside


func get_save_data() -> Dictionary:
	return {
		"inside": _inside,
		"return_pos": [_return_pos.x, _return_pos.y, _return_pos.z],
	}


func load_save_data(data: Dictionary) -> void:
	if data.is_empty():
		return
	var inside_val: Variant = data.get("inside", false)
	var inside: bool = inside_val if typeof(inside_val) == TYPE_BOOL else false
	var rp: Variant = data.get("return_pos", [])
	if typeof(rp) == TYPE_ARRAY and (rp as Array).size() == 3:
		var rp_arr: Array = rp as Array
		var ok_vals: bool = typeof(rp_arr[0]) in [TYPE_INT, TYPE_FLOAT] and typeof(rp_arr[1]) in [TYPE_INT, TYPE_FLOAT] and typeof(rp_arr[2]) in [TYPE_INT, TYPE_FLOAT]
		if ok_vals:
			var rp_vec: Vector3 = Vector3(float(rp_arr[0]), float(rp_arr[1]), float(rp_arr[2]))
			if rp_vec.is_finite():
				_return_pos = rp_vec
				_has_pending_return = true
				_pending_return = rp_vec
	_inside = inside
	_pending_inside = inside
	if inside:
		_pending_tp = true
		set_process(true)
