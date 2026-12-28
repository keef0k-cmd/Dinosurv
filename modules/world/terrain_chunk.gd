class_name TerrainChunk
extends StaticBody3D
## Чанк рельефа: меш (под-меши по биомам) и HeightMapShape3D.
## Сетка world-aligned: вершина (i, j) клетки coord — мир (coord.x*N + i)*CELL, (coord.y*N + j)*CELL.

const CELL: float = WorldGenConfig.CELL
const N: int = WorldGenConfig.CHUNK_CELLS
const UV_SPAN: float = WorldGenConfig.CHUNK_SIZE * 12.0

var chunk_coord: Vector2i = Vector2i.ZERO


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
	var mesh: ArrayMesh = _build_mesh(padded, w, origin_x, origin_z)
	var mesh_node: MeshInstance3D = MeshInstance3D.new()
	mesh_node.name = "Mesh"
	mesh_node.mesh = mesh
	add_child(mesh_node)


func _build_mesh(padded: PackedFloat32Array, w: int, origin_x: float, origin_z: float) -> ArrayMesh:
	var biome_tools: Dictionary = {}
	var biome_counts: Dictionary = {}
	for j in N:
		for i in N:
			var cx: float = origin_x + float(i) * CELL + CELL * 0.5
			var cz: float = origin_z + float(j) * CELL + CELL * 0.5
			var biome: String = Terrain.biome_at(cx, cz)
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
