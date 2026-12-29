class_name BuildGhost
extends MeshInstance3D
## Призрак постройки: бокс по габариту элемента, зелёный/красный через материал.

var _mat_valid: StandardMaterial3D = null
var _mat_invalid: StandardMaterial3D = null
var _current_id: StringName = &""
var _box_mesh: MeshInstance3D = null


func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false
	_box_mesh = MeshInstance3D.new()
	_box_mesh.name = "GhostBox"
	_box_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_box_mesh)
	_mat_valid = StandardMaterial3D.new()
	_mat_valid.albedo_color = Color(0.25, 0.9, 0.3, 0.55)
	_mat_valid.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_valid.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_valid.cull_mode = BaseMaterial3D.CULL_DISABLED
	SurfaceTextures.make_matte(_mat_valid)
	_mat_invalid = StandardMaterial3D.new()
	_mat_invalid.albedo_color = Color(0.9, 0.2, 0.2, 0.55)
	_mat_invalid.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat_invalid.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat_invalid.cull_mode = BaseMaterial3D.CULL_DISABLED
	SurfaceTextures.make_matte(_mat_invalid)
	rotation = Vector3.ZERO


func show_piece(element: Dictionary, piece_id: StringName = &"") -> void:
	if piece_id != _current_id:
		_current_id = piece_id
		var box: BoxMesh = BoxMesh.new()
		box.size = element.get("size", Vector3.ONE)
		_box_mesh.mesh = box
		_box_mesh.position = Vector3(0.0, box.size.y * 0.5, 0.0)
	_box_mesh.material_override = _mat_valid
	visible = true


func set_preview(valid: bool) -> void:
	_box_mesh.material_override = _mat_valid if valid else _mat_invalid


func hide_ghost() -> void:
	visible = false


func rotate_to(steps: int) -> void:
	rotation.y = float(steps) * PI * 0.5
