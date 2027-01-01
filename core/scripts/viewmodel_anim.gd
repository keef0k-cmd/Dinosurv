class_name ViewmodelAnim
extends RefCounted
## Анимации модели инструмента в руке от первого лица: замах и удар по классу
## инструмента, удочка (заброс, подсечка, подмотка). Анимируется корень модели
## (ребёнок узла ViewModel), базовая поза запоминается в метаданных узла.

const BASE_POS: String = "vm_base_pos"
const BASE_ROT: String = "vm_base_rot"
const TWEEN_KEY: String = "vm_tween"


static func swing(model: Node3D, kind: StringName) -> void:
	var tw: Tween = _begin(model)
	if tw == null:
		return
	var p: Vector3 = model.get_meta(BASE_POS) as Vector3
	var r: Vector3 = model.get_meta(BASE_ROT) as Vector3
	var back: float = 0.14
	match kind:
		&"axe":
			_phase(tw, model, p, r + Vector3(0.0, -25.0, -40.0), 0.10, Tween.EASE_OUT)
			_phase(tw, model, p, r + Vector3(0.0, 10.0, 35.0), 0.10, Tween.EASE_IN)
			back = 0.14
		&"pickaxe":
			_phase(tw, model, p, r + Vector3(-55.0, 0.0, 0.0), 0.12, Tween.EASE_OUT)
			_phase(tw, model, p, r + Vector3(30.0, 0.0, 0.0), 0.10, Tween.EASE_IN)
			back = 0.14
		&"knife":
			_phase(tw, model, p + Vector3(0.0, 0.0, -0.10), r, 0.07, Tween.EASE_OUT)
			back = 0.10
		&"spear":
			_phase(tw, model, p + Vector3(0.0, 0.0, -0.18), r + Vector3(10.0, 0.0, 0.0), 0.08, Tween.EASE_OUT)
			back = 0.12
		&"club":
			_phase(tw, model, p, r + Vector3(0.0, 35.0, 0.0), 0.10, Tween.EASE_OUT)
			_phase(tw, model, p, r + Vector3(0.0, -30.0, 0.0), 0.10, Tween.EASE_IN)
			back = 0.14
		&"bow":
			_phase(tw, model, p + Vector3(0.0, 0.0, 0.06), r + Vector3(-10.0, 0.0, 0.0), 0.12, Tween.EASE_OUT)
			_phase(tw, model, p + Vector3(0.0, 0.0, -0.04), r, 0.08, Tween.EASE_IN)
			back = 0.12
		_:
			_phase(tw, model, p, r + Vector3(-35.0, -5.0, 18.0), 0.09, Tween.EASE_OUT)
			_phase(tw, model, p, r + Vector3(35.0, -25.0, -22.0), 0.10, Tween.EASE_IN)
			back = 0.16
	_phase(tw, model, p, r, back, Tween.EASE_OUT)


static func cast_rod(model: Node3D, on_release: Callable = Callable()) -> void:
	var tw: Tween = _begin(model)
	if tw == null:
		return
	var p: Vector3 = model.get_meta(BASE_POS) as Vector3
	var r: Vector3 = model.get_meta(BASE_ROT) as Vector3
	_phase(tw, model, p + Vector3(0.0, 0.06, 0.08), r + Vector3(-35.0, 0.0, 0.0), 0.25, Tween.EASE_OUT)
	if on_release.is_valid():
		tw.tween_callback(on_release)
	_phase(tw, model, p + Vector3(0.0, -0.04, -0.10), r + Vector3(25.0, 0.0, 0.0), 0.12, Tween.EASE_IN)
	_phase(tw, model, p, r, 0.35, Tween.EASE_OUT)


static func hook(model: Node3D) -> void:
	var tw: Tween = _begin(model)
	if tw == null:
		return
	var p: Vector3 = model.get_meta(BASE_POS) as Vector3
	var r: Vector3 = model.get_meta(BASE_ROT) as Vector3
	_phase(tw, model, p + Vector3(0.0, 0.10, 0.02), r + Vector3(-25.0, 0.0, 0.0), 0.10, Tween.EASE_OUT)
	_phase(tw, model, p, r, 0.14, Tween.EASE_OUT)


static func reel(model: Node3D) -> void:
	var tw: Tween = _begin(model)
	if tw == null:
		return
	var p: Vector3 = model.get_meta(BASE_POS) as Vector3
	var r: Vector3 = model.get_meta(BASE_ROT) as Vector3
	for i in 3:
		_phase(tw, model, p + Vector3(0.0, 0.03, 0.02), r + Vector3(12.0, 0.0, 0.0), 0.06, Tween.EASE_OUT)
		_phase(tw, model, p, r, 0.06, Tween.EASE_OUT)


static func stop(model: Node3D) -> void:
	if model == null or not is_instance_valid(model):
		return
	_kill(model)
	if model.has_meta(BASE_POS):
		model.position = model.get_meta(BASE_POS) as Vector3
		model.remove_meta(BASE_POS)
	if model.has_meta(BASE_ROT):
		model.rotation_degrees = model.get_meta(BASE_ROT) as Vector3
		model.remove_meta(BASE_ROT)


static func _begin(model: Node3D) -> Tween:
	if model == null or not is_instance_valid(model) or not model.is_inside_tree():
		return null
	_kill(model)
	if not model.has_meta(BASE_POS):
		model.set_meta(BASE_POS, model.position)
		model.set_meta(BASE_ROT, model.rotation_degrees)
	var tw: Tween = model.create_tween()
	model.set_meta(TWEEN_KEY, tw)
	return tw


static func _kill(model: Node3D) -> void:
	if not model.has_meta(TWEEN_KEY):
		return
	var old: Tween = model.get_meta(TWEEN_KEY) as Tween
	if old != null and old.is_valid():
		old.kill()
	model.remove_meta(TWEEN_KEY)


static func _phase(tw: Tween, model: Node3D, pos: Vector3, rot: Vector3, dur: float, ease: Tween.EaseType) -> void:
	tw.tween_property(model, "position", pos, dur).set_trans(Tween.TRANS_QUAD).set_ease(ease)
	tw.parallel().tween_property(model, "rotation_degrees", rot, dur).set_trans(Tween.TRANS_QUAD).set_ease(ease)
