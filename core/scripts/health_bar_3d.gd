class_name HealthBar3D
extends Node3D
## Полоска здоровья над головой: цветная полоса + цифры «47/60».
##
## Собирается кодом, ничего не нужно ставить в сцене. Всегда разворачивается
## к камере (billboard), поэтому видна с любой стороны.
##
## Использование:
##   var bar := HealthBar3D.new()
##   add_child(bar)
##   bar.set_value(47.0, 60.0)
##
## Полоска сама прячется, когда здоровье полное (если hide_when_full = true),
## и меняет цвет: зелёный → жёлтый → красный.

@export var bar_width: float = 0.9
@export var bar_height: float = 0.085
@export var show_numbers: bool = true
@export var hide_when_full: bool = false
## Высота цифр над полоской (в метрах).
@export var label_offset_y: float = 0.15
@export var label_pixel_size: float = 0.0035

var _bg: Sprite3D = null
var _fill: Sprite3D = null
var _label: Label3D = null
var _white: ImageTexture = null

var _current: float = 0.0
var _maximum: float = 0.0
var _built: bool = false


func _ready() -> void:
	_build()


func _build() -> void:
	if _built:
		return
	_built = true
	if _white == null:
		_white = _make_white_texture()

	_bg = _make_sprite(Color(0.05, 0.06, 0.07, 0.85))
	_bg.name = "BarBackground"
	_bg.scale = Vector3(bar_width + 0.06, bar_height + 0.045, 1.0)
	_bg.position = Vector3(-(bar_width + 0.06) * 0.5, 0.0, 0.0)
	add_child(_bg)

	_fill = _make_sprite(Color(0.35, 0.78, 0.35, 1.0))
	_fill.name = "BarFill"
	_fill.scale = Vector3(bar_width, bar_height, 1.0)
	_fill.position = Vector3(-bar_width * 0.5, 0.0, -0.005)
	add_child(_fill)

	if show_numbers:
		_label = Label3D.new()
		_label.name = "BarLabel"
		_label.text = ""
		_label.font_size = 44
		_label.pixel_size = label_pixel_size
		_label.outline_size = 14
		_label.outline_modulate = Color(0.05, 0.05, 0.05, 0.95)
		_label.modulate = Color(1.0, 0.98, 0.92)
		_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		_label.position = Vector3(0.0, label_offset_y, 0.0)
		add_child(_label)


func _make_white_texture() -> ImageTexture:
	var img: Image = Image.create(1, 1, false, Image.FORMAT_RGBA8)
	img.fill(Color.WHITE)
	return ImageTexture.create_from_image(img)


func _make_sprite(color: Color) -> Sprite3D:
	var s: Sprite3D = Sprite3D.new()
	s.texture = _white
	s.pixel_size = 1.0
	s.centered = false
	s.shaded = false
	s.double_sided = true
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.no_depth_test = true
	s.render_priority = 3
	s.modulate = color
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	return s


## Обновить полоску: текущее и максимальное здоровье.
func set_value(current_value: float, maximum_value: float) -> void:
	_current = current_value
	_maximum = maximum_value
	if not _built:
		_build()
	if _maximum <= 0.0:
		visible = false
		return
	var ratio: float = clampf(_current / _maximum, 0.0, 1.0)
	if _fill != null:
		_fill.scale.x = maxf(0.001, bar_width * ratio)
		_fill.modulate = _color_for(ratio)
	if _label != null:
		_label.text = "%d/%d" % [int(round(maxf(0.0, _current))), int(round(_maximum))]
	visible = not (hide_when_full and ratio >= 0.999)


## Зелёный, когда здоровья много, красный — когда мало.
func _color_for(ratio: float) -> Color:
	if ratio > 0.6:
		return Color(0.35, 0.8, 0.35)
	if ratio > 0.3:
		return Color(0.95, 0.78, 0.3)
	return Color(0.88, 0.3, 0.26)


func get_current() -> float:
	return _current


func get_maximum() -> float:
	return _maximum
