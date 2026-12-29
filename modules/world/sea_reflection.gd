extends Node

const MIRROR_SCALE: float = 0.5
const MIN_SIZE: int = 64
const SEA_OFFSET: float = 0.02

var _vp: SubViewport = null
var _cam: Camera3D = null


func _ready() -> void:
	var sea: Node = get_parent()
	if sea == null or not (sea is MeshInstance3D):
		return
	var mi: MeshInstance3D = sea as MeshInstance3D
	_vp = SubViewport.new()
	_vp.name = "MirrorViewport"
	_vp.size = Vector2i(640, 360)
	_vp.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_vp.msaa_3d = Viewport.MSAA_DISABLED
	_vp.transparent_bg = false
	_vp.handle_input_locally = false
	_vp.audio_listener_enable_3d = false
	_vp.gui_disable_input = true
	_cam = Camera3D.new()
	_cam.name = "MirrorCamera"
	_cam.cull_mask = 1
	_cam.near = 0.05
	_cam.far = 1400.0
	_cam.current = true
	_vp.add_child(_cam)
	add_child(_vp)
	var src: Material = mi.get_active_material(0)
	if src is ShaderMaterial:
		var dup: ShaderMaterial = (src as ShaderMaterial).duplicate() as ShaderMaterial
		if dup != null:
			dup.set_shader_parameter("reflection_strength", 0.85)
			dup.set_shader_parameter("water_specular", 0.12)
			mi.material_override = dup
	mi.layers = 2
	set_process(false)


func _process(_delta: float) -> void:
	if _vp == null or _cam == null:
		return
	var main_cam: Camera3D = get_viewport().get_camera_3d()
	if main_cam == null:
		return
	var vs: Vector2 = get_viewport().get_visible_rect().size
	var w: int = maxi(int(vs.x * MIRROR_SCALE), MIN_SIZE)
	var h: int = maxi(int(vs.y * MIRROR_SCALE), MIN_SIZE)
	if _vp.size != Vector2i(w, h):
		_vp.size = Vector2i(w, h)
	var sea_y: float = WorldGenConfig.SEA_LEVEL - SEA_OFFSET
	var t: Transform3D = main_cam.global_transform
	var b: Basis = t.basis
	var pos: Vector3 = Vector3(t.origin.x, 2.0 * sea_y - t.origin.y, t.origin.z)
	var right: Vector3 = Vector3(-b.x.x, b.x.y, b.x.z)
	var up: Vector3 = Vector3(b.y.x, -b.y.y, b.y.z)
	var back: Vector3 = Vector3(b.z.x, -b.z.y, b.z.z)
	_cam.global_transform = Transform3D(Basis(right, up, back), pos)
	_cam.fov = main_cam.fov
	_cam.near = main_cam.near
	_cam.far = main_cam.far
