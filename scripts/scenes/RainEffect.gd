## RainEffect.gd — NetWars
## Pure matrix green rain (no teal/purple — matches concept art)
extends Node2D

var font_size:      int   = 14
var column_spacing: int   = 20
var speed_min:      float = 65.0
var speed_max:      float = 260.0
var trail_length:   int   = 16
var rain_opacity:   float = 0.60

## Pure matrix-green palette
var c_head   := Color(1.00, 1.00, 1.00, 1.0)   # white  — tip of each drop
var c_bright := Color(0.22, 1.00, 0.42, 1.0)   # neon green
var c_mid    := Color(0.00, 0.65, 0.22, 1.0)   # medium green
var c_dark   := Color(0.00, 0.30, 0.10, 0.85)  # dim green
var c_dim    := Color(0.00, 0.08, 0.03, 0.00)  # transparent tail

const KATAKANA := "アイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワヲン"
const DIGITS   := "0123456789"
const HEX_CAPS := "ABCDEF"

class Column:
	var x:         float
	var y:         float
	var speed:     float
	var max_trail: int
	var chars:     Array[String] = []

	func setup(px: float, scr_h: float,
			   sp_min: float, sp_max: float,
			   trail: int, charset: Array[String]) -> void:
		x         = px
		speed     = randf_range(sp_min, sp_max)
		max_trail = trail + randi() % 10
		y         = randf_range(-scr_h, 0.0)
		_refill(charset)

	func _refill(charset: Array[String]) -> void:
		chars.clear()
		for _i in range(max_trail):
			chars.append(charset[randi() % charset.size()])

	func advance(delta: float, scr_h: float, charset: Array[String]) -> bool:
		y += speed * delta
		if randf() < 0.28:
			chars[randi() % chars.size()] = charset[randi() % charset.size()]
		return y - float(max_trail) * 14.0 > scr_h

var _columns:  Array[Column] = []
var _charset:  Array[String] = []
var _font:     Font
var _scr_size: Vector2

func _ready() -> void:
	for ch in KATAKANA + DIGITS + HEX_CAPS:
		_charset.append(ch)
	_font     = ThemeDB.fallback_font
	_scr_size = Vector2(get_viewport().get_visible_rect().size)
	_build_columns()
	modulate.a = rain_opacity
	set_process(true)

func _build_columns() -> void:
	_columns.clear()
	var n := int(_scr_size.x / float(column_spacing)) + 2
	for i in range(n):
		var col := Column.new()
		col.setup(float(i) * float(column_spacing) + 4.0,
				  _scr_size.y, speed_min, speed_max,
				  trail_length, _charset)
		_columns.append(col)

func _process(delta: float) -> void:
	for col in _columns:
		if col.advance(delta, _scr_size.y, _charset):
			col.y     = randf_range(-_scr_size.y * 0.45, -12.0)
			col.speed = randf_range(speed_min, speed_max)
	queue_redraw()

func _draw() -> void:
	for col in _columns:
		var n := col.chars.size()
		for i in range(n):
			var cy := col.y - float(i) * float(font_size)
			if cy < -float(font_size) or cy > _scr_size.y + float(font_size):
				continue
			var t := float(i) / float(n)
			var draw_col: Color
			if i == 0:
				draw_col = c_head
			elif t < 0.10:
				draw_col = c_head.lerp(c_bright, t / 0.10)
			elif t < 0.40:
				draw_col = c_bright.lerp(c_mid, (t - 0.10) / 0.30)
			elif t < 0.72:
				draw_col = c_mid.lerp(c_dark, (t - 0.40) / 0.32)
			else:
				draw_col = c_dark.lerp(c_dim, (t - 0.72) / 0.28)
			draw_string(_font, Vector2(col.x, cy), col.chars[i],
				HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, draw_col)
