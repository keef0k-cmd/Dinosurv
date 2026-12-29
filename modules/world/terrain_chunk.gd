class_name TerrainChunk
extends StaticBody3D
## Чанк рельефа: меш (под-меши по биомам) и HeightMapShape3D.
## Сетка world-aligned: вершина (i, j) клетки coord — мир (coord.x*N + i)*CELL, (coord.y*N + j)*CELL.

const CELL: float = WorldGenConfig.CELL
const N: int = WorldGenConfig.CHUNK_CELLS
const UV_SPAN: float = WorldGenConfig.CHUNK_SIZE * 12.0
const EDGE_WARP: float = 12.0
const EDGE_FREQ: float = 0.06

var chunk_coord: Vector2i = Vector2i.ZERO

static var _edge_noise: FastNoiseLite = null
static var _edge_seed: int = -1


static func _ensure_edge_noise() -> void:
	if _edge_noise != null and _edge_seed == Terrain.world_seed:
		return
	_edge_seed = Terrain.world_seed
	_edge_noise = FastNoiseLite.new()
	_edge_noise.seed = Terrain.world_seed + 909
	_edge_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_edge_noise.frequency = EDGE_FREQ
	_edge_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	_edge_noise.fractal_octaves = 2
	_edge_noise.fractal_gain = 0.4


static func _edge_offset(x: float, z: float) -> Vector2:
	_ensure_edge_noise()
	return Vector2(_edge_noise.get_noise_2d(x, z), _edge_noise.get_noise_2d(x + 137.3, z + 71.7)) * EDGE_WARP


static func build(coord: Vector2i) -> TerrainChunk:
	var chunk: TerrainChunk = TerrainChunk.new()
	chunk.chunk_coord = coord
	chunk.name = "Chunk_%s_%s" % [str(coord.x).replace("-", "m"), str(coord.y).replace("-", "m")]
	chunk.position = Vector3(float(coord.x * N) * CELL, 0.0, float(coord.y * N) * CELL)
	chunk._build_chunk()
	return chunk


func _build_chunk() -> void:
	var origin_x: float = float(chunk_coord.x * N) * CELL
	var origin_z: float = float(chunk_coord.y * N) * CELL
	var w: int = N + 3
	var padded: PackedFloat32Array = PackedFloat32Array()
	padded.resize(w * w)
	for pz in w:
		var world_z: float = origin_z + float(pz - 1) * CELL
		for px in w:
			var world_x: float = origin_x + float(px - 1) * CELL
			padded[pz * w + px] = Terrain.height_at(world_x, world_z)
	var grid: int = N + 1
	var heights: PackedFloat32Array = PackedFloat32Array()
	heights.resize(grid * grid)
	for j in grid:
		for i in grid:
			heights[j * grid + i] = padded[(j + 1) * w + (i + 1)]
	var shape: HeightMapShape3D = HeightMapShape3D.new()
	shape.map_width = grid
	shape.map_depth = grid
	shape.map_data = heights
	var col: CollisionShape3D = CollisionShape3D.new()
	col.name = "CollisionShape3D"
	col.shape = shape
	col.position = Vector3(float(N) * CELL * 0.5, 0.0, float(N) * CELL * 0.5)
	col.scale = Vector3(CELL, 1.0, CELL)
	add_child(col)
	var blended: ShaderMaterial = Terrain.terrain_material()
	var mesh: ArrayMesh
	if blended != null:
		mesh = _build_mesh_blended(padded, w, origin_x, origin_z, blended)
	else:
		mesh = _build_mesh(padded, w, origin_x, origin_z)
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = "Mesh"
	mesh_node.mesh = mesh
	add_child(mesh_node)
	_build_river_water(origin_x, origin_z)


func _build_river_water(origin_x: float, origin_z: float) -> void:
	if not WorldGenConfig.RIVERS_ENABLED:
		return
	var mat: ShaderMaterial = Terrain.river_material()
	if mat == null:
		return
	var sub: float = CELL * 0.5
	var g: int = N * 2 + 1
	var masks: PackedFloat32Array = PackedFloat32Array()
	masks.resize(g * g)
	for pz in g:
		var wz: float = origin_z + float(pz) * sub
		for px in g:
			masks[pz * g + px] = Terrain.river_mask_at(origin_x + float(px) * sub, wz)
	var st: SurfaceTool = null
	var count: int = 0
	var levels: PackedFloat32Array = PackedFloat32Array()
	levels.resize(g * g)
	levels.fill(-1.0e30)
	var grounds: PackedFloat32Array = PackedFloat32Array()
	grounds.resize(g * g)
	grounds.fill(-1.0e30)
	for j in N:
		for i in N:
			var i0: int = i * 2
			var j0: int = j * 2
			if maxf(maxf(masks[j0 * g + i0], masks[j0 * g + i0 + 2]), maxf(masks[(j0 + 2) * g + i0], masks[(j0 + 2) * g + i0 + 2])) <= 0.02:
				continue
			for sj in 2:
				for si in 2:
					var qi: int = i0 + si
					var qj: int = j0 + sj
					var na: int = qj * g + qi
					var nb: int = na + 1
					var nc: int = na + g
					var nd: int = nc + 1
					var ma: float = masks[na]
					var mb: float = masks[nb]
					var mc: float = masks[nc]
					var md: float = masks[nd]
					if maxf(maxf(ma, mb), maxf(mc, md)) <= 0.08:
						continue
					var qx: float = origin_x + float(qi) * sub
					var qz: float = origin_z + float(qj) * sub
					var ga: float = _water_ground(qx, qz, ma, na, grounds)
					var gb: float = _water_ground(qx + sub, qz, mb, nb, grounds)
					var gc: float = _water_ground(qx, qz + sub, mc, nc, grounds)
					var gd: float = _water_ground(qx + sub, qz + sub, md, nd, grounds)
					var ya: float = _water_level(qx, qz, na, levels)
					var yb: float = _water_level(qx + sub, qz, nb, levels)
					var yc: float = _water_level(qx, qz + sub, nc, levels)
					var yd: float = _water_level(qx + sub, qz + sub, nd, levels)
					var fa: float = ya - ga
					var fb: float = yb - gb
					var fc: float = yc - gc
					var fd: float = yd - gd
					if maxf(maxf(fa, fb), maxf(fc, fd)) <= 0.04:
						continue
					var poly: Array = [Vector4(qx, qz, ya, fa), Vector4(qx + sub, qz, yb, fb), Vector4(qx + sub, qz + sub, yd, fd), Vector4(qx, qz + sub, yc, fc)]
					var kept: Array = []
					for k in 4:
						var p: Vector4 = poly[k]
						var nv: Vector4 = poly[(k + 1) % 4]
						if p.w >= 0.0:
							kept.append(p)
						if (p.w >= 0.0) != (nv.w >= 0.0):
							var cv: Vector4 = _water_cross(p, nv)
							if cv.w >= 0.0:
								kept.append(cv)
					if kept.size() < 3:
						continue
					if st == null:
						st = SurfaceTool.new()
						st.begin(Mesh.PRIMITIVE_TRIANGLES)
					var base: int = count
					for k in kept.size():
						var v: Vector4 = kept[k]
						_add_wv(st, v.x, v.z, v.y, origin_x, origin_z)
					for k in range(1, kept.size() - 1):
						st.add_index(base)
						st.add_index(base + k)
						st.add_index(base + k + 1)
					count += kept.size()
	if count == 0 or st == null:
		return
	var mesh: ArrayMesh = ArrayMesh.new()
	var arrays: Array = st.commit_to_arrays()
	if arrays.is_empty():
		return
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat)
	var water: MeshInstance3D = MeshInstance3D.new()
	water.name = "River"
	water.mesh = mesh
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)


func _water_level(wx: float, wz: float, idx: int, levels: PackedFloat32Array) -> float:
	var y: float = levels[idx]
	if y < -1.0e20:
		y = Terrain.river_water_level(wx, wz)
		levels[idx] = y
	return y


func _water_ground(wx: float, wz: float, mask: float, idx: int, grounds: PackedFloat32Array) -> float:
	var h: float = grounds[idx]
	if h < -1.0e20:
		h = Terrain.height_with_mask(wx, wz, mask)
		grounds[idx] = h
	return h


func _water_cross(p: Vector4, q: Vector4) -> Vector4:
	var pos: float = 0.0 if p.w >= 0.0 else 1.0
	var t: float = clampf(p.w / (p.w - q.w), 0.0, 1.0)
	for it in 5:
		var wx: float = lerpf(p.x, q.x, t)
		var wz: float = lerpf(p.y, q.y, t)
		var y: float = Terrain.river_water_level(wx, wz)
		var ground: float = Terrain.height_at(wx, wz)
		if y - ground >= 0.005:
			return Vector4(wx, wz, y, 0.0)
		t = lerpf(t, pos, 0.25)
	return Vector4(-1.0, -1.0, 0.0, -1.0)


func _add_wv(st: SurfaceTool, wx: float, y: float, wz: float, origin_x: float, origin_z: float) -> void:
	st.set_normal(Vector3.UP)
	st.set_uv(Vector2(wx / 8.0, wz / 8.0))
	st.add_vertex(Vector3(wx - origin_x, y, wz - origin_z))


func _build_mesh(padded: PackedFloat32Array, w: int, origin_x: float, origin_z: float) -> ArrayMesh:
	var biome_tools: Dictionary = {}
	var biome_counts: Dictionary = {}
	for j in N:
		for i in N:
			var cx: float = origin_x + float(i) * CELL + CELL * 0.5
			var cz: float = origin_z + float(j) * CELL + CELL * 0.5
			var h_real: float = Terrain.height_at(cx, cz)
			var biome: String
			var dx: float = cx - Terrain.spawn_center.x
			var dz: float = cz - Terrain.spawn_center.z
			var flat2: float = Terrain.FLAT_RADIUS * Terrain.FLAT_RADIUS
			var d2: float = dx * dx + dz * dz
			if d2 <= flat2:
				biome = "grass"
			elif d2 <= flat2 * 4.0 and h_real <= Terrain.SAND_MIN:
				biome = "grass"
			elif h_real <= WorldGenConfig.SAND_HEIGHT or h_real >= WorldGenConfig.STONE_HEIGHT:
				biome = Terrain.biome_at_height(cx, cz, h_real)
			else:
				var off: Vector2 = _edge_offset(cx, cz)
				biome = Terrain.biome_at_moisture(cx, cz, h_real, Terrain.moisture_at(cx + off.x, cz + off.y))
			if not biome_tools.has(biome):
				var tool: SurfaceTool = SurfaceTool.new()
				tool.begin(Mesh.PRIMITIVE_TRIANGLES)
				biome_tools[biome] = tool
				biome_counts[biome] = 0
			var st: SurfaceTool = biome_tools[biome]
			var base: int = biome_counts[biome]
			biome_counts[biome] = base + 4
			_add_vertex(st, padded, w, i, j, origin_x, origin_z)
			_add_vertex(st, padded, w, i + 1, j, origin_x, origin_z)
			_add_vertex(st, padded, w, i, j + 1, origin_x, origin_z)
			_add_vertex(st, padded, w, i + 1, j + 1, origin_x, origin_z)
			st.add_index(base)
			st.add_index(base + 1)
			st.add_index(base + 2)
			st.add_index(base + 1)
			st.add_index(base + 3)
			st.add_index(base + 2)
	var mesh: ArrayMesh = ArrayMesh.new()
	for biome in Terrain.BIOME_ORDER:
		if not biome_tools.has(biome):
			continue
		var tool: SurfaceTool = biome_tools[biome]
		tool.generate_tangents()
		var arrays: Array = tool.commit_to_arrays()
		if arrays.is_empty():
			continue
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		mesh.surface_set_material(mesh.get_surface_count() - 1, Terrain.biome_material(biome))
	return mesh


func _add_vertex(st: SurfaceTool, padded: PackedFloat32Array, w: int, i: int, j: int, origin_x: float, origin_z: float) -> void:
	var pi: int = i + 1
	var pj: int = j + 1
	var h: float = padded[pj * w + pi]
	var dh_dx: float = (padded[pj * w + pi + 1] - padded[pj * w + pi - 1]) / (2.0 * CELL)
	var dh_dz: float = (padded[(pj + 1) * w + pi] - padded[(pj - 1) * w + pi]) / (2.0 * CELL)
	var normal: Vector3 = Vector3(-dh_dx, 1.0, -dh_dz).normalized()
	st.set_normal(normal)
	var wx: float = origin_x + float(i) * CELL
	var wz: float = origin_z + float(j) * CELL
	st.set_uv(Vector2(wx / UV_SPAN, wz / UV_SPAN))
	st.add_vertex(Vector3(float(i) * CELL, h, float(j) * CELL))


func _vertex_weights(wx: float, wz: float, h: float, mask: float = -1.0) -> Array:
	var m: float = 0.0
	var near_spawn: bool = false
	var dx: float = wx - Terrain.spawn_center.x
	var dz: float = wz - Terrain.spawn_center.z
	var flat2: float = Terrain.FLAT_RADIUS * Terrain.FLAT_RADIUS
	var d2: float = dx * dx + dz * dz
	if d2 <= flat2:
		near_spawn = true
	elif d2 <= flat2 * 4.0 and h <= Terrain.SAND_MIN:
		near_spawn = true
	if not near_spawn:
		var off: Vector2 = _edge_offset(wx, wz)
		m = Terrain.moisture_at(wx + off.x, wz + off.y)
	var w_snow: float = smoothstep(Terrain.SNOW_HEIGHT - 3.0, Terrain.SNOW_HEIGHT + 3.0, h)
	var w_stone: float = smoothstep(Terrain.STONE_HEIGHT - 2.5, Terrain.STONE_HEIGHT + 2.5, h) * (1.0 - w_snow)
	var w_sand: float = 0.0 if near_spawn else (1.0 - smoothstep(Terrain.SAND_HEIGHT - 1.6, Terrain.SAND_HEIGHT + 1.6, h)) * (1.0 - w_stone)
	var mid: float = clampf(1.0 - w_snow - w_stone - w_sand, 0.0, 1.0)
	var f_f: float = 0.0
	var f_d: float = 0.0
	if not near_spawn:
		f_f = smoothstep(Terrain.MOIST_FOREST - 0.09, Terrain.MOIST_FOREST + 0.09, m)
		f_d = 1.0 - smoothstep(Terrain.MOIST_DIRT - 0.09, Terrain.MOIST_DIRT + 0.09, m)
	var w_forest: float = mid * f_f
	var w_dirt: float = mid * f_d
	var w_grass: float = maxf(mid - w_forest - w_dirt, 0.0)
	var rm: float = mask if mask >= 0.0 else Terrain.river_mask_at(wx, wz)
	var rk: float = smoothstep(0.08, 0.35, rm)
	if rk > 0.0:
		var mass: float = w_grass + w_forest + w_dirt + w_sand
		w_grass *= 1.0 - rk
		w_forest *= 1.0 - rk
		w_sand *= 1.0 - rk
		w_dirt = w_dirt * (1.0 - rk) + mass * rk
	return [Color(w_grass, w_forest, w_dirt, w_sand), Vector2(w_stone, w_snow)]


func _build_mesh_blended(padded: PackedFloat32Array, w: int, origin_x: float, origin_z: float, mat: ShaderMaterial) -> ArrayMesh:
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mg: int = N + 1
	var masks: PackedFloat32Array = PackedFloat32Array()
	masks.resize(mg * mg)
	for mj in mg:
		var mz: float = origin_z + float(mj) * CELL
		for mi in mg:
			masks[mj * mg + mi] = Terrain.river_mask_at(origin_x + float(mi) * CELL, mz)
	for j in N:
		for i in N:
			var index_base: int = (j * N + i) * 4
			_add_vertex_blended(st, padded, w, i, j, origin_x, origin_z, masks[j * mg + i])
			_add_vertex_blended(st, padded, w, i + 1, j, origin_x, origin_z, masks[j * mg + i + 1])
			_add_vertex_blended(st, padded, w, i, j + 1, origin_x, origin_z, masks[(j + 1) * mg + i])
			_add_vertex_blended(st, padded, w, i + 1, j + 1, origin_x, origin_z, masks[(j + 1) * mg + i + 1])
			st.add_index(index_base)
			st.add_index(index_base + 1)
			st.add_index(index_base + 2)
			st.add_index(index_base + 1)
			st.add_index(index_base + 3)
			st.add_index(index_base + 2)
	var mesh: ArrayMesh = ArrayMesh.new()
	var arrays: Array = st.commit_to_arrays()
	if arrays.is_empty():
		return mesh
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(0, mat)
	return mesh


func _add_vertex_blended(st: SurfaceTool, padded: PackedFloat32Array, w: int, i: int, j: int, origin_x: float, origin_z: float, mask: float = -1.0) -> void:
	var pi: int = i + 1
	var pj: int = j + 1
	var h: float = padded[pj * w + pi]
	var dh_dx: float = (padded[pj * w + pi + 1] - padded[pj * w + pi - 1]) / (2.0 * CELL)
	var dh_dz: float = (padded[(pj + 1) * w + pi] - padded[(pj - 1) * w + pi]) / (2.0 * CELL)
	var normal: Vector3 = Vector3(-dh_dx, 1.0, -dh_dz).normalized()
	var wx: float = origin_x + float(i) * CELL
	var wz: float = origin_z + float(j) * CELL
	var weights: Array = _vertex_weights(wx, wz, h, mask)
	st.set_normal(normal)
	st.set_uv(Vector2(wx / UV_SPAN, wz / UV_SPAN))
	st.set_uv2(weights[1] as Vector2)
	st.set_color(weights[0] as Color)
	st.add_vertex(Vector3(float(i) * CELL, h, float(j) * CELL))
