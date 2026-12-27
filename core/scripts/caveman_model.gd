extends Node3D
## Анимация модели кавмена (FBX — один меш без костей).
## Двигает ноги, руки и голову через шейдер caveman_anim.gdshader:
##   - при ходьбе (по скорости Actor) — шаг ногами, руками, покачивание;
##   - play_attack() — замах дубиной;
##   - в покое — голова медленно осматривается.
## Этот скрипт стоит на узле «Model» внутри Visual у жителя.

const SHADER_PATH: String = "res://core/shaders/caveman_anim.gdshader"
const STEP_SPEED: float = 6.4
const ATTACK_TIME: float = 0.45

var _mat: ShaderMaterial = null
var _actor: CharacterBody3D = null
var _walk: float = 0.0
var _phase: float = 0.0
var _attack: float = 0.0
var _attack_active: bool = false
var _time: float = 0.0
var _yaw: float = 0.0


## Вызывается из HumanoidVisual.build_caveman ДО ready.
func setup(
	model: Node3D,
	texture: Texture2D,
	skin_tint: Color = Color.WHITE,
	clothes_tint: Color = Color.WHITE,
	tint_mask: Texture2D = null
) -> void:
	if model != null:
		add_child(model)
	var shader: Shader = load(SHADER_PATH) as Shader
	if shader == null:
		return
	_mat = ShaderMaterial.new()
	_mat.shader = shader
	if texture != null:
		_mat.set_shader_parameter("albedo_tex", texture)
	# Тинт расы работает только с маской (R — кожа, G — одежда).
	if tint_mask != null:
		_mat.set_shader_parameter("tint_mask", tint_mask)
		_mat.set_shader_parameter("skin_tint", Vector3(skin_tint.r, skin_tint.g, skin_tint.b))
		_mat.set_shader_parameter("clothes_tint", Vector3(clothes_tint.r, clothes_tint.g, clothes_tint.b))
		_mat.set_shader_parameter("use_tint", 1.0)
	for n in find_children("*", "MeshInstance3D", true, false):
		var mi: MeshInstance3D = n as MeshInstance3D
		if mi != null:
			mi.material_override = _mat


## Замах дубиной (вызывается из Actor.play_attack_anim).
func play_attack() -> void:
	_attack_active = true
	_attack = 0.0


## Красная вспышка при ранении (вместо смены albedo у обычных материалов).
func play_flash() -> void:
	if _mat == null:
		return
	_mat.set_shader_parameter("flash", 0.55)
	var tw: Tween = create_tween()
	tw.tween_method(_set_flash, 0.55, 0.0, 0.16)


func _set_flash(v: float) -> void:
	if _mat != null:
		_mat.set_shader_parameter("flash", v)


func get_attack_progress() -> float:
	return _attack


func get_walk_amount() -> float:
	return _walk


func get_head_yaw() -> float:
	return _yaw


func _process(delta: float) -> void:
	_time += delta
	# Ищем Actor: Model -> Visual -> Actor.
	if _actor == null:
		var vis: Node = get_parent()
		if vis != null:
			_actor = vis.get_parent() as CharacterBody3D
	# Скорость ходьбы.
	var moving: float = 0.0
	if _actor != null:
		var v: Vector3 = _actor.velocity
		moving = clampf(Vector2(v.x, v.z).length() / 1.2, 0.0, 1.0)
	_walk = move_toward(_walk, moving, delta * 5.0)
	if _walk > 0.01:
		_phase += delta * STEP_SPEED * (0.6 + 0.4 * _walk)
	# Замах дубиной.
	if _attack_active:
		_attack += delta / ATTACK_TIME
		if _attack >= 1.0:
			_attack = 1.0
			_attack_active = false
	else:
		_attack = 0.0
	# Голова: в покое осматривается, на ходу смотрит вперёд.
	var target: float = sin(_time * 0.7) * 0.38 if _walk < 0.3 else sin(_time * 2.0) * 0.08
	_yaw = move_toward(_yaw, target, delta * 1.4)
	if _mat == null:
		return
	_mat.set_shader_parameter("walk_phase", _phase)
	_mat.set_shader_parameter("walk_amount", _walk)
	_mat.set_shader_parameter("attack", _attack)
	_mat.set_shader_parameter("head_yaw", _yaw)
	_mat.set_shader_parameter("head_pitch", 0.0)
