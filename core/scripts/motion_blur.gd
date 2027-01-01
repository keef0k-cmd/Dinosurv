extends CanvasLayer

const SETTINGS_PATH: String = "user://settings.cfg"
const SETTINGS_SECTION: String = "video"
const SETTINGS_KEY: String = "motion_blur"
const SHADER_PATH: String = "res://core/shaders/motion_blur.gdshader"
const MAX_BLUR_UV: float = 0.004
const STRENGTH_CUTOFF: float = 0.02
const CHECK_INTERVAL: float = 0.25
const TURN_FULL_SPEED: float = 2.5
const SPEED_WEIGHT: float = 0.15
const TURN_WEIGHT: float = 0.17

var _rect: ColorRect = null
var _mat: ShaderMaterial = null
var _player: Node = null
var _prev_basis: Basis = Basis.IDENTITY
var _has_prev: bool = false
var _enabled: bool = true
var _check_timer: float = 0.0
var _settings_mtime: int = -1


func _ready() -> void:
	layer = 0
	var shader: Shader = load(SHADER_PATH) as Shader
	if shader == null:
		_mat = null
		visible = false
		set_process(false)
		return
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	_mat.set_shader_parameter("strength", 0.0)
	_mat.set_shader_parameter("blur_vec", Vector2.ZERO)
	_rect = ColorRect.new()
	_rect.name = "BlurRect"
	_rect.color = Color(1.0, 1.0, 1.0, 1.0)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rect.material = _mat
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_read_setting()
	visible = false
	set_process(true)


func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer >= CHECK_INTERVAL:
		_check_timer = 0.0
		var mtime: int = FileAccess.get_modified_time(SETTINGS_PATH)
		if mtime != _settings_mtime:
			_settings_mtime = mtime
			_read_setting()
	if not _enabled:
		if _has_prev or visible:
			visible = false
			_mat.set_shader_parameter("strength", 0.0)
			_mat.set_shader_parameter("blur_vec", Vector2.ZERO)
		_has_prev = false
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player")
	var cam: Camera3D = get_viewport().get_camera_3d()
	if cam == null:
		_apply(0.0, Vector2.ZERO)
		_has_prev = false
		return
	var cur_basis: Basis = cam.global_transform.basis.orthonormalized()
	var turn_vec: Vector2 = Vector2.ZERO
	var turn_rate: float = 0.0
	if _has_prev:
		var prev_q: Quaternion = _prev_basis.get_rotation_quaternion()
		var cur_q: Quaternion = cur_basis.get_rotation_quaternion()
		var dq: Quaternion = prev_q.inverse() * cur_q
		if dq.w < 0.0:
			dq = Quaternion(-dq.x, -dq.y, -dq.z, -dq.w)
		var angle: float = 2.0 * acos(clampf(dq.w, 0.0, 1.0))
		var axis: Vector3 = Vector3.ZERO
		var sin_half: float = sqrt(maxf(0.0, 1.0 - dq.w * dq.w))
		if sin_half > 0.00001:
			axis = (cur_basis.transposed() * Vector3(dq.x, dq.y, dq.z)) / sin_half
		var local_rot: Vector3 = axis * angle
		turn_rate = angle / maxf(delta, 0.0001)
		turn_vec = Vector2(-local_rot.y, local_rot.x)
	_prev_basis = cur_basis
	_has_prev = true
	var speed: float = 0.0
	var move_vec: Vector2 = Vector2.ZERO
	if _player != null and is_instance_valid(_player) and _player is CharacterBody3D:
		var body: CharacterBody3D = _player as CharacterBody3D
		var vel: Vector3 = body.velocity
		speed = Vector2(vel.x, vel.z).length()
		if speed > 0.01:
			var local_v: Vector3 = cur_basis.transposed() * vel
			move_vec = Vector2(local_v.x, -local_v.z)
	var move_speed: float = float(_player.get("move_speed")) if _player != null and is_instance_valid(_player) else 6.0
	var sprint_mult: float = float(_player.get("sprint_multiplier")) if _player != null and is_instance_valid(_player) else 1.7
	var excess: float = clampf((speed / maxf(move_speed, 0.01) - 1.0) / maxf(sprint_mult - 1.0, 0.01), 0.0, 1.0)
	var turn_norm: float = clampf(turn_rate / TURN_FULL_SPEED, 0.0, 1.0)
	var strength: float = clampf(excess * SPEED_WEIGHT + turn_norm * TURN_WEIGHT, 0.0, 1.0)
	if strength < STRENGTH_CUTOFF:
		_apply(0.0, Vector2.ZERO)
		return
	var dir: Vector2 = Vector2.ZERO
	if move_vec.length_squared() > 0.000001:
		dir += move_vec.normalized() * excess * SPEED_WEIGHT
	if turn_vec.length_squared() > 0.000001:
		dir += turn_vec.normalized() * turn_norm * TURN_WEIGHT
	if dir.length_squared() > 0.000001:
		dir = dir.normalized()
	else:
		dir = Vector2(0.0, 1.0)
	var blur: Vector2 = dir * MAX_BLUR_UV * strength
	_apply(strength, blur)


func _apply(strength: float, blur: Vector2) -> void:
	if _mat == null:
		return
	if strength < STRENGTH_CUTOFF:
		visible = false
		_mat.set_shader_parameter("strength", 0.0)
		_mat.set_shader_parameter("blur_vec", Vector2.ZERO)
		return
	visible = true
	_mat.set_shader_parameter("strength", strength)
	_mat.set_shader_parameter("blur_vec", blur)


func _read_setting() -> void:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		_enabled = true
		return
	_enabled = bool(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY, true))
