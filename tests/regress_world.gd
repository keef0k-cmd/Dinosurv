extends Node

var _is_runner: bool = false
var _run_started: bool = false
var _spawn_pending: bool = false
var _ok: int = 0
var _fail: int = 0
var _fail_names: Array[String] = []


func _ready() -> void:
	if _is_runner:
		if _run_started:
			return
		_run_started = true
		await _run()
		return
	if _spawn_pending:
		return
	_spawn_pending = true
	_spawn_runner.call_deferred()


func _spawn_runner() -> void:
	var r: Node = Node.new()
	r.name = "RegressWorldRunner"
	r.set_script(load("res://tests/regress_world.gd") as Script)
	r.set("_is_runner", true)
	get_tree().root.add_child(r)
	get_tree().change_scene_to_file("res://main.tscn")


func _run() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	var sp: Node = _find_spawner()
	var waited: int = await _wait_world(sp, 1200)
	if waited < 0:
		print("REG91W: world_timeout=true chunks=%d" % _chunk_count(sp))
		print("RESULT: FAIL")
		get_tree().quit(1)
		return
	print("REG91W: world_ready=true waited=%d" % waited)
	for _i in 3:
		await get_tree().process_frame
	var chunks: int = _chunk_count(sp)
	var objects: int = _spawn_count(sp)
	var dinos: int = _dino_count()
	var nests: int = _group_size("dino_nest")
	var epoch: int = _group_size("epoch_animal")
	var objects_lo: int = 2150 if (WorldGenConfig.RIVERS_ENABLED or GameRules.VILLAGES_ENABLED) else 2246
	var objects_hi: int = 2300 if (WorldGenConfig.RIVERS_ENABLED or GameRules.VILLAGES_ENABLED) else 2250
	_expect("chunks_ok", chunks >= 81 and chunks <= 121)
	_expect("objects_range", objects >= objects_lo and objects <= objects_hi)
	_expect("dinos_27", dinos == 27)
	_expect("nests_ok", nests == (6 if WorldGenConfig.RIVERS_ENABLED else 12))
	_expect("epoch_10", epoch == 10)
	_expect("player_exists", get_tree().get_first_node_in_group("player") != null)
	var saves_ok: int = 0
	var slot3_path: String = SaveManager.get_save_path(3)
	var slot3_bak: String = SaveManager.get_backup_path(3)
	var had_slot3: bool = FileAccess.file_exists(slot3_path)
	var had_slot3_bak: bool = FileAccess.file_exists(slot3_bak)
	var slot3_text: PackedByteArray = FileAccess.get_file_as_bytes(slot3_path) if had_slot3 else PackedByteArray()
	var slot3_bak_text: PackedByteArray = FileAccess.get_file_as_bytes(slot3_bak) if had_slot3_bak else PackedByteArray()
	for i in range(10):
		var tag: String = "cycle_%d" % (i + 1)
		var save_ok: bool = SaveManager.save_game(3)
		var load_ok: bool = false
		var w2: int = -1
		var c2: int = 0
		var d2: int = 0
		var n2: int = 0
		if save_ok:
			load_ok = SaveManager.load_game(3)
		if load_ok:
			var sp2: Node = _find_spawner()
			w2 = await _wait_world(sp2, 1200)
			if w2 >= 0:
				for _k in 3:
					await get_tree().process_frame
				c2 = _chunk_count(sp2)
				d2 = _dino_count()
				n2 = _group_size("dino_nest")
		if save_ok and load_ok and w2 >= 0 and c2 >= 81 and c2 <= 121 and d2 == 27 and n2 == (6 if WorldGenConfig.RIVERS_ENABLED else 12):
			saves_ok += 1
			_ok += 1
		else:
			_fail += 1
			_fail_names.append(tag)
			print("FAIL: %s save=%s load=%s waited=%d chunks=%d dinos=%d nests=%d" % [
				tag, str(save_ok), str(load_ok), w2, c2, d2, n2
			])
	SaveManager.delete_save(3)
	if had_slot3:
		_restore_file(slot3_path, slot3_text)
	if had_slot3_bak:
		_restore_file(slot3_bak, slot3_bak_text)
	for _f in 3:
		await get_tree().process_frame
	var f_sp: Node = _find_spawner()
	chunks = _chunk_count(f_sp)
	objects = _spawn_count(f_sp)
	dinos = _dino_count()
	nests = _group_size("dino_nest")
	epoch = _group_size("epoch_animal")
	var orphans: int = int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_expect("orphans_zero", orphans == 0)
	print("REG91W: chunks=%d objects=%d dinos=%d nests=%d epoch=%d saves=%d/10 orphans=%d" % [
		chunks, objects, dinos, nests, epoch, saves_ok, orphans
	])
	_finish()


func _wait_world(sp: Node, max_frames: int) -> int:
	if sp == null or not is_instance_valid(sp):
		return -1
	var frames: int = 0
	while frames < max_frames:
		if _world_ready(sp):
			return frames
		await get_tree().process_frame
		frames += 1
		if frames % 200 == 0:
			print("REG91W: wait_frame=%d chunks=%d" % [frames, _chunk_count(sp)])
	if _world_ready(sp):
		return frames
	return -1


func _world_ready(sp: Node) -> bool:
	if sp == null or not is_instance_valid(sp):
		return false
	var raw: Variant = sp.get("_loaded_chunks")
	if not (raw is Dictionary):
		return false
	var loaded: Dictionary = raw as Dictionary
	if loaded.size() < 81 or loaded.size() > 121:
		return false
	var raw_queue: Variant = sp.get("_spawn_queue")
	if raw_queue is Array and not (raw_queue as Array).is_empty():
		return false
	var raw_active: Variant = sp.get("_spawn_active")
	if raw_active is Dictionary and not (raw_active as Dictionary).is_empty():
		return false
	var raw_job: Variant = sp.get("_spawn_job")
	if raw_job is Dictionary and not (raw_job as Dictionary).is_empty():
		return false
	return true


func _chunk_count(sp: Node) -> int:
	if sp == null or not is_instance_valid(sp):
		return 0
	var raw: Variant = sp.get("_loaded_chunks")
	if raw is Dictionary:
		var loaded: Dictionary = raw as Dictionary
		return loaded.size()
	return 0


func _spawn_count(sp: Node) -> int:
	if sp == null or not is_instance_valid(sp):
		return 0
	if not sp.has_method("get_spawned_count"):
		return 0
	var raw: Variant = sp.call("get_spawned_count")
	if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
		return int(raw)
	return 0


func _dino_count() -> int:
	var raw: Variant = DinoManager.call("get_dino_count")
	if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
		return int(raw)
	return 0


func _group_size(group: String) -> int:
	return get_tree().get_nodes_in_group(group).size()


func _find_spawner() -> Node:
	var scene: Node = get_tree().current_scene
	if scene == null:
		return null
	return scene.get_node_or_null("World/Resources")


func _restore_file(path: String, data: PackedByteArray) -> void:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_buffer(data)
	f.close()


func _expect(name: String, cond: bool) -> void:
	if cond:
		_ok += 1
	else:
		_fail += 1
		_fail_names.append(name)
		print("FAIL: " + name)


func _finish() -> void:
	if _fail == 0:
		var total: int = _ok + _fail
		print("RESULT: %d/%d PASS" % [total, total])
		get_tree().quit(0)
	else:
		print("RESULT: FAIL")
		print("FAILED: " + ", ".join(_fail_names))
		get_tree().quit(1)
