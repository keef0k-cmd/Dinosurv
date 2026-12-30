extends Node

const STEP: float = 1.5
const MAX_SLOPE: float = 0.55
const MIN_HEIGHT: float = 0.05
const MAX_HEIGHT: float = 11.0
const WIDTH: float = 1.4
const PAIR_LIMIT: int = 4
const SEED_SALT: int = 488
const DELAYED_BUILD: float = 3.0

var _root: Node3D = null
var _built: bool = false
var _timer_armed: bool = false
var _mesh: BoxMesh = null
var _material: StandardMaterial3D = null
var _last_signature: int = 0


func _ready() -> void:
	Events.colony_stage_changed.connect(_on_colony_stage_changed)
	Events.game_loaded.connect(_on_game_loaded)
	call_deferred("refresh")


func _exit_tree() -> void:
	if Events.colony_stage_changed.is_connected(_on_colony_stage_changed):
		Events.colony_stage_changed.disconnect(_on_colony_stage_changed)
	if Events.game_loaded.is_connected(_on_game_loaded):
		Events.game_loaded.disconnect(_on_game_loaded)


func _on_colony_stage_changed(_stage: int, _title: String) -> void:
	call_deferred("refresh")


func _on_game_loaded(_slot: int) -> void:
	call_deferred("refresh")


func refresh() -> void:
	build_trails()
	if not _built and not _timer_armed:
		_timer_armed = true
		var tree: SceneTree = get_tree()
		if tree != null:
			tree.create_timer(DELAYED_BUILD).timeout.connect(_on_delayed_build)


func _on_delayed_build() -> void:
	_timer_armed = false
	if _built:
		return
	if not is_inside_tree():
		return
	var villages: Array = ForeignVillages.get_all()
	if villages.is_empty():
		return
	build_trails()


func _ensure_assets() -> void:
	if _mesh != null and _material != null:
		return
	_material = StandardMaterial3D.new()
	_material.albedo_color = Color(0.78, 0.7, 0.6)
	var tex: Texture2D = SurfaceTextures.get_albedo("dirt")
	if tex != null:
		_material.albedo_texture = tex
	SurfaceTextures.make_matte(_material)
	_mesh = BoxMesh.new()
	_mesh.size = Vector3(1.0, 0.06, 0.7)
	_mesh.material = _material


func _ensure_root() -> Node3D:
	if _root != null and is_instance_valid(_root):
		return _root
	_root = Node3D.new()
	_root.name = "VillageTrails"
	var scene: Node = get_tree().current_scene
	if scene != null:
		scene.add_child(_root)
	else:
		add_child(_root)
	return _root


func _clear() -> void:
	if _root == null or not is_instance_valid(_root):
		_root = null
		return
	for child in _root.get_children():
		_root.remove_child(child)
		child.queue_free()


func _center_point() -> Vector3:
	if ColonyManager != null and ColonyManager.is_colony_founded():
		var c: Vector3 = ColonyManager.get_center()
		if c.is_finite():
			return c
	return Terrain.spawn_center


func _village_id(v: Variant) -> String:
	if v == null or not is_instance_valid(v):
		return ""
	if v.has_method("get_village_id"):
		return String(v.call("get_village_id"))
	var prop: Variant = v.get("village_id")
	if prop is String:
		return String(prop)
	return ""


func _clear_radius(v: Variant) -> float:
	if v != null and is_instance_valid(v) and v.has_method("get_clear_radius"):
		var r: float = float(v.call("get_clear_radius"))
		if r > 0.0:
			return r
	return 12.0


func _pair_list(villages: Array) -> Array:
	var result: Array = []
	var seen: Dictionary = {}
	var n: int = villages.size()
	var a_ids: Array = []
	for a in villages:
		a_ids.append(_village_id(a))
	for i in range(n):
		var a: Variant = villages[i]
		var a_id: String = String(a_ids[i])
		if a_id == "":
			continue
		var ap: Array = []
		var apv: Variant = a.get("produce")
		if apv is Array:
			ap = apv as Array
		if ap.is_empty():
			continue
		for j in range(n):
			if i == j:
				continue
			var b: Variant = villages[j]
			var b_id: String = String(a_ids[j])
			if b_id == "" or b_id == a_id:
				continue
			var bg: Array = []
			var bgv: Variant = b.get("goods")
			if bgv is Array:
				bg = bgv as Array
			var ok: bool = false
			for raw in ap:
				if bg.has(String(raw)):
					ok = true
					break
			if not ok:
				continue
			var key: int = i * n + j
			var rev: int = j * n + i
			if seen.has(key) or seen.has(rev):
				continue
			seen[key] = true
			result.append([a, b])
			if result.size() >= PAIR_LIMIT:
				return result
	return result


func _signature(villages: Array, center: Vector3) -> int:
	var parts: Array = [center, Terrain.world_seed]
	for v in villages:
		var vid: String = _village_id(v)
		var pos: Vector3 = Vector3.ZERO
		if v is Node3D and is_instance_valid(v):
			pos = (v as Node3D).global_position
		var apv: Variant = v.get("produce")
		var bgv: Variant = v.get("goods")
		parts.append([vid, pos, _clear_radius(v), apv, bgv])
	return hash(parts)


func build_trails() -> void:
	var villages: Array = ForeignVillages.get_all()
	var center: Vector3 = _center_point()
	var sig: int = _signature(villages, center)
	if _built and sig == _last_signature and (_root == null or is_instance_valid(_root)):
		return
	_clear()
	_built = false
	if villages.is_empty():
		_built = true
		_last_signature = sig
		print("VillageTrails: троп 0, сегментов 0, деревень 0")
		return
	_ensure_assets()
	var root: Node3D = _ensure_root()
	var pairs: Array = _pair_list(villages)
	var route_count: int = 0
	var seg_count: int = 0
	var pair_log: Array = []
	var idx: int = 0
	for v in villages:
		idx += 1
		if not (v is Node3D) or not is_instance_valid(v):
			continue
		var pos: Vector3 = (v as Node3D).global_position
		var vid: String = _village_id(v)
		if vid == "":
			vid = "v%d" % idx
		var made: int = _build_route(root, pos, center, _clear_radius(v), "Trail_%s_center" % vid, hash([vid, SEED_SALT, Terrain.world_seed]))
		if made > 0:
			route_count += 1
			seg_count += made
	for p in pairs:
		var pair: Array = p as Array
		var a: Variant = pair[0]
		var b: Variant = pair[1]
		if not (a is Node3D) or not (b is Node3D):
			continue
		var a_id: String = _village_id(a)
		var b_id: String = _village_id(b)
		var a_pos: Vector3 = (a as Node3D).global_position
		var b_pos: Vector3 = (b as Node3D).global_position
		var made_pair: int = _build_route(root, a_pos, b_pos, _clear_radius(a), "Trail_%s_%s" % [a_id, b_id], hash([a_id, b_id, SEED_SALT, Terrain.world_seed]))
		if made_pair > 0:
			route_count += 1
			seg_count += made_pair
			pair_log.append("%s → %s" % [a_id, b_id])
	_built = true
	_last_signature = sig
	print("VillageTrails: троп %d, сегментов %d, деревень %d" % [route_count, seg_count, villages.size()])
	if not pair_log.is_empty():
		print("VillageTrails: маршруты %s" % [", ".join(pair_log)])


func _build_route(root: Node3D, from: Vector3, to: Vector3, start_radius: float, node_name: String, seed_value: int) -> int:
	var dir2: Vector2 = Vector2(to.x - from.x, to.z - from.z)
	var length: float = dir2.length()
	if length < 3.0:
		return 0
	var n: Vector2 = dir2 / length
	var perp: Vector2 = Vector2(-n.y, n.x)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = seed_value
	var start_d: float = clampf(start_radius * 0.85, 0.0, maxf(0.0, length - 2.0))
	var total: float = length - start_d
	var count: int = int(floor(total / STEP))
	if count <= 0:
		return 0
	var side_phase: float = rng.randf_range(0.0, TAU)
	var side_amp: float = rng.randf_range(1.2, 2.6)
	var transforms: Array = []
	for i in range(count + 1):
		var d: float = start_d + float(i) * STEP
		var edge_w: float = clampf(float(i) / 6.0, 0.0, 1.0) * clampf(float(count - i) / 6.0, 0.0, 1.0)
		var w: float = sin(float(i) * 0.35 + side_phase) * side_amp * edge_w
		var dw: float = cos(float(i) * 0.35 + side_phase) * side_amp * 0.35 * edge_w
		var px: float = from.x + n.x * d + perp.x * w
		var pz: float = from.z + n.y * d + perp.y * w
		var h: float = Terrain.height_at(px, pz)
		if h <= MIN_HEIGHT or h > MAX_HEIGHT:
			continue
		if Terrain.river_mask_at(px, pz) > 0.1:
			continue
		var hx: float = Terrain.height_at(px + 2.0, pz)
		var hz: float = Terrain.height_at(px, pz + 2.0)
		if absf(hx - h) > MAX_SLOPE or absf(hz - h) > MAX_SLOPE:
			continue
		var tangent: Vector2 = n * STEP + perp * dw
		var yaw: float = atan2(tangent.x, tangent.y)
		for _k in range(2):
			var side: float = rng.randf_range(-0.5, 0.5) * WIDTH * 0.5
			var cx: float = px + perp.x * side
			var cz: float = pz + perp.y * side
			var ch: float = Terrain.height_at(cx, cz)
			if ch <= MIN_HEIGHT or ch > MAX_HEIGHT:
				continue
			if Terrain.river_mask_at(cx, cz) > 0.1:
				continue
			var sx: float = rng.randf_range(0.5, 0.85)
			var sz: float = rng.randf_range(0.5, 0.8)
			var yaw_off: float = rng.randf_range(-0.35, 0.35)
			var basis: Basis = Basis(Vector3.UP, yaw + yaw_off).scaled(Vector3(sx, 1.0, sz))
			transforms.append(Transform3D(basis, Vector3(cx, ch + 0.04, cz)))
	if transforms.is_empty():
		return 0
	var mm: MultiMesh = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = _mesh
	mm.instance_count = transforms.size()
	var box: AABB = AABB()
	var mesh_aabb: AABB = _mesh.get_aabb()
	for i in transforms.size():
		var xf: Transform3D = transforms[i] as Transform3D
		mm.set_instance_transform(i, xf)
		if i == 0:
			box = xf * mesh_aabb
		else:
			box = box.merge(xf * mesh_aabb)
	var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.custom_aabb = box.grow(0.5)
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.name = node_name
	root.add_child(mmi)
	return transforms.size()
