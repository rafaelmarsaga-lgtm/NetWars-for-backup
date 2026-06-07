extends Control

## ============================================================
## DaySelect.gd — NetWars
## Carousel day selector. ◀ ▶ arrows browse days; the current
## day is shown large with the next day peeking on the right.
## Replaces the old grid-style LevelSelect.
## ============================================================

var _cur:   int = 1
var _count: int = LevelDatabase.TOTAL_LEVELS

# UI refs
var _num_lbl:    Label
var _name_lbl:   Label
var _sub_lbl:    Label
var _diff_lbl:   Label
var _status_lbl: Label
var _enemy_lbl:  Label
var _play_btn:   Button
var _arrow_l:    Button
var _arrow_r:    Button
var _prog_fill:  ColorRect
var _prog_lbl:   Label
var _peek_lbl:   Label
var _dots:       Array = []

# Palette
const C_BG    := Color(0.018, 0.026, 0.018)
const C_GREEN := Color(0.22, 1.00, 0.42)
const C_GMID  := Color(0.00, 0.72, 0.26)
const C_GDIM  := Color(0.00, 0.38, 0.13)
const C_PANEL := Color(0.00, 0.045, 0.018)
const C_WHITE := Color(0.92, 0.96, 0.92)
const C_BODY  := Color(0.66, 0.88, 0.70)

func _ready() -> void:
	# Start on the highest unlocked, not-yet-completed day for convenience
	for i in range(1, _count + 1):
		if GameManager.is_level_unlocked(i) and not GameManager.is_level_completed(i):
			_cur = i
			break
		elif GameManager.is_level_unlocked(i):
			_cur = i
	_build_ui()
	_refresh()

# ------------------------------------------------------------------ #
func _build_ui() -> void:
	var vp := Vector2(get_viewport_rect().size)

	var bg := ColorRect.new()
	bg.color = C_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var rain := Node2D.new()
	rain.set_script(load("res://scripts/scenes/RainEffect.gd"))
	rain.z_index = -6
	add_child(rain)

	_vignette(vp)

	# Header
	var hdr := Label.new()
	hdr.text = "SELECT YOUR DAY"
	hdr.add_theme_font_size_override("font_size", 34)
	hdr.add_theme_color_override("font_color", C_GREEN)
	hdr.add_theme_color_override("font_outline_color", Color(0, 0.30, 0.10))
	hdr.add_theme_constant_override("outline_size", 3)
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.position = Vector2(0, 26)
	hdr.size = Vector2(vp.x, 46)
	add_child(hdr)

	var sub := Label.new()
	sub.text = ">  Your career in cybersecurity begins here  <"
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.85))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(0, 72)
	sub.size = Vector2(vp.x, 22)
	add_child(sub)

	var cy := vp.y * 0.46

	# ── Peeking "next day" card (decorative, right of main) ──
	var peek_w := 230.0
	var peek_h := 250.0
	var ps := StyleBoxFlat.new()
	ps.bg_color           = Color(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.55)
	ps.border_color       = Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.35)
	ps.set_border_width_all(1)
	ps.set_corner_radius_all(4)
	ps.content_margin_left = 16; ps.content_margin_top = 16
	var peek := PanelContainer.new()
	peek.add_theme_stylebox_override("panel", ps)
	peek.position = Vector2(vp.x / 2.0 + 175, cy - peek_h / 2.0)
	peek.size     = Vector2(peek_w, peek_h)
	add_child(peek)
	_peek_lbl = Label.new()
	_peek_lbl.add_theme_font_size_override("font_size", 14)
	_peek_lbl.add_theme_color_override("font_color", Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.55))
	_peek_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_peek_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	peek.add_child(_peek_lbl)

	# ── Main day card ──
	var card_w := 440.0
	var card_h := 300.0
	var card_x := vp.x / 2.0 - card_w / 2.0
	var card_y := cy - card_h / 2.0

	var cs := StyleBoxFlat.new()
	cs.bg_color           = Color(C_PANEL.r, C_PANEL.g, C_PANEL.b, 0.96)
	cs.border_color       = C_GREEN
	cs.set_border_width_all(1)
	cs.border_width_top   = 3
	cs.border_width_left  = 3
	cs.set_corner_radius_all(5)
	cs.content_margin_left = 26; cs.content_margin_right = 26
	cs.content_margin_top  = 20; cs.content_margin_bottom = 20
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", cs)
	card.position = Vector2(card_x, card_y)
	card.size     = Vector2(card_w, card_h)
	add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 9)
	card.add_child(vbox)

	_num_lbl = Label.new()
	_num_lbl.add_theme_font_size_override("font_size", 44)
	_num_lbl.add_theme_color_override("font_color", C_GREEN)
	_num_lbl.add_theme_color_override("font_outline_color", Color(0, 0.25, 0.08))
	_num_lbl.add_theme_constant_override("outline_size", 3)
	vbox.add_child(_num_lbl)

	var div := ColorRect.new()
	div.color = Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.35)
	div.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(div)

	_name_lbl = Label.new()
	_name_lbl.add_theme_font_size_override("font_size", 22)
	_name_lbl.add_theme_color_override("font_color", C_WHITE)
	_name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_name_lbl)

	_sub_lbl = Label.new()
	_sub_lbl.add_theme_font_size_override("font_size", 13)
	_sub_lbl.add_theme_color_override("font_color", Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.85))
	_sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_sub_lbl)

	_diff_lbl = Label.new()
	_diff_lbl.add_theme_font_size_override("font_size", 14)
	vbox.add_child(_diff_lbl)

	_enemy_lbl = Label.new()
	_enemy_lbl.add_theme_font_size_override("font_size", 12)
	_enemy_lbl.add_theme_color_override("font_color", Color(0.9, 0.4, 0.4, 0.85))
	_enemy_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_enemy_lbl)

	_status_lbl = Label.new()
	_status_lbl.add_theme_font_size_override("font_size", 15)
	vbox.add_child(_status_lbl)

	# ── Arrows ──
	_arrow_l = _arrow("◀", vp.x / 2.0 - 320, cy - 42, func(): _nav(-1))
	_arrow_r = _arrow("▶", vp.x / 2.0 + 250, cy - 42, func(): _nav(1))

	# ── Play button ──
	var bs := StyleBoxFlat.new()
	bs.bg_color = Color(0.00, 0.22, 0.08)
	bs.border_color = C_GREEN
	bs.set_border_width_all(2)
	bs.set_corner_radius_all(5)
	var bhs := bs.duplicate() as StyleBoxFlat
	bhs.bg_color = Color(0.00, 0.34, 0.12)
	_play_btn = Button.new()
	_play_btn.custom_minimum_size = Vector2(card_w, 52)
	_play_btn.position = Vector2(card_x, card_y + card_h + 14)
	_play_btn.add_theme_font_size_override("font_size", 18)
	_play_btn.add_theme_color_override("font_color", C_GREEN)
	_play_btn.add_theme_stylebox_override("normal", bs)
	_play_btn.add_theme_stylebox_override("hover", bhs)
	_play_btn.pressed.connect(_on_play)
	add_child(_play_btn)

	# ── Day dots ──
	_build_dots(vp)

	# ── Progress bar ──
	var bar_w := 560.0
	var bar_x := vp.x / 2.0 - bar_w / 2.0
	var bar_y := vp.y - 70.0
	var pbg := ColorRect.new()
	pbg.color = Color(C_GDIM.r * 0.3, C_GDIM.g * 0.3, C_GDIM.b * 0.3, 0.7)
	pbg.position = Vector2(bar_x, bar_y); pbg.size = Vector2(bar_w, 6)
	add_child(pbg)
	_prog_fill = ColorRect.new()
	_prog_fill.color = C_GREEN
	_prog_fill.position = Vector2(bar_x, bar_y); _prog_fill.size = Vector2(0, 6)
	add_child(_prog_fill)
	_prog_lbl = Label.new()
	_prog_lbl.add_theme_font_size_override("font_size", 12)
	_prog_lbl.add_theme_color_override("font_color", Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.75))
	_prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prog_lbl.position = Vector2(vp.x / 2.0 - 220, bar_y + 10)
	_prog_lbl.size = Vector2(440, 18)
	add_child(_prog_lbl)

	# ── Back button ──
	var back := Button.new()
	back.text = "◀ BACK"
	back.custom_minimum_size = Vector2(120, 38)
	back.position = Vector2(18, 22)
	back.add_theme_font_size_override("font_size", 14)
	back.add_theme_color_override("font_color", C_GREEN)
	var backs := StyleBoxFlat.new()
	backs.bg_color = Color(0.0, 0.10, 0.04)
	backs.border_color = Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.7)
	backs.set_border_width_all(1); backs.set_corner_radius_all(3)
	back.add_theme_stylebox_override("normal", backs)
	back.pressed.connect(func(): GameManager.go_to_main_menu())
	add_child(back)

func _build_dots(vp: Vector2) -> void:
	_dots.clear()
	var gap := 26.0
	var total_w := float(_count) * gap
	var sx := vp.x / 2.0 - total_w / 2.0 + gap / 2.0
	var dy := vp.y - 102.0
	for i in range(_count):
		var dot := ColorRect.new()
		dot.position = Vector2(sx + float(i) * gap, dy)
		dot.size = Vector2(10, 10)
		add_child(dot)
		_dots.append(dot)

func _arrow(txt: String, x: float, y: float, cb: Callable) -> Button:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0, 0.10, 0.04)
	s.border_color = Color(C_GMID.r, C_GMID.g, C_GMID.b, 0.75)
	s.set_border_width_all(2); s.set_corner_radius_all(8)
	var hs := s.duplicate() as StyleBoxFlat
	hs.bg_color = Color(0.0, 0.22, 0.08); hs.border_color = C_GREEN
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(70, 84)
	b.position = Vector2(x, y)
	b.add_theme_font_size_override("font_size", 34)
	b.add_theme_color_override("font_color", C_GREEN)
	b.add_theme_stylebox_override("normal", s)
	b.add_theme_stylebox_override("hover", hs)
	b.pressed.connect(cb)
	add_child(b)
	return b

func _nav(dir: int) -> void:
	var nd := clampi(_cur + dir, 1, _count)
	_cur = nd
	_refresh()

func _refresh() -> void:
	var ld:   Dictionary = LevelDatabase.get_level(_cur)
	var unl:  bool = GameManager.is_level_unlocked(_cur)
	var done: bool = GameManager.is_level_completed(_cur)
	var dcount: int = (GameManager.player_data.get("completed_levels", []) as Array).size()
	var score:  int = GameManager.player_data.get("score", 0)

	_num_lbl.text = "DAY  %02d" % _cur
	_num_lbl.add_theme_color_override("font_color",
		C_GREEN if unl else Color(0.2, 0.3, 0.22))

	_name_lbl.text = (ld.get("name", "Unknown") as String) if unl else "[ LOCKED ]"
	_name_lbl.add_theme_color_override("font_color",
		C_WHITE if unl else Color(0.30, 0.38, 0.32))

	_sub_lbl.text = (ld.get("subtitle", "") as String) if unl \
		else "Complete the previous day to unlock this mission."

	if unl:
		_diff_lbl.text = "🎯  " + (ld.get("difficulty", "?") as String)
		_diff_lbl.add_theme_color_override("font_color", ld.get("difficulty_color", Color.WHITE))
		var enemy: Dictionary = ld.get("enemy", {})
		_enemy_lbl.text = "⚠  Threat: " + (enemy.get("name", "Unknown") as String)
	else:
		_diff_lbl.text = ""
		_enemy_lbl.text = ""

	if done:
		_status_lbl.text = "✅  COMPLETED"
		_status_lbl.add_theme_color_override("font_color", Color(0.0, 1.0, 0.4))
	elif unl:
		_status_lbl.text = "▶  READY TO PLAY"
		_status_lbl.add_theme_color_override("font_color", C_GREEN)
	else:
		_status_lbl.text = "🔒  LOCKED"
		_status_lbl.add_theme_color_override("font_color", Color(0.30, 0.36, 0.30))

	_play_btn.text = ("▶   START DAY %d" % _cur) if unl else "🔒   LOCKED"
	_play_btn.disabled = not unl

	# Peek next day
	if _cur < _count:
		var nd: Dictionary = LevelDatabase.get_level(_cur + 1)
		var nunl := GameManager.is_level_unlocked(_cur + 1)
		if nunl:
			_peek_lbl.text = "DAY %02d\n\n%s\n%s" % [
				_cur + 1, nd.get("name", ""), nd.get("subtitle", "")]
		else:
			_peek_lbl.text = "DAY %02d\n\n🔒 Locked" % (_cur + 1)
	else:
		_peek_lbl.text = "— End of\n   current\n   missions —"

	# Progress
	var vp := Vector2(get_viewport_rect().size)
	_prog_fill.size = Vector2(560.0 * float(dcount) / float(_count), 6)
	_prog_lbl.text = "Career Progress: %d / %d days   |   Score: %d" % [dcount, _count, score]

	# Dots
	for i in range(_dots.size()):
		var did := i + 1
		var d := _dots[i] as ColorRect
		if GameManager.is_level_completed(did):
			d.color = Color(0.0, 0.9, 0.35)
		elif GameManager.is_level_unlocked(did):
			d.color = Color(0.8, 0.85, 0.8)
		else:
			d.color = Color(0.15, 0.20, 0.15)
		# Highlight current
		d.size = Vector2(14, 14) if did == _cur else Vector2(10, 10)

	# Arrow dimming
	_arrow_l.modulate = Color(1,1,1) if _cur > 1 else Color(0.3, 0.4, 0.32)
	_arrow_r.modulate = Color(1,1,1) if _cur < _count else Color(0.3, 0.4, 0.32)

func _vignette(vp: Vector2) -> void:
	_grad(Rect2(0,0,vp.x,150), Color(0,0,0,0.92), Color(0,0,0,0), true)
	_grad(Rect2(0,vp.y-120,vp.x,120), Color(0,0,0,0), Color(0,0,0,0.90), true)
	_grad(Rect2(0,0,100,vp.y), Color(0,0,0,0.72), Color(0,0,0,0), false)
	_grad(Rect2(vp.x-100,0,100,vp.y), Color(0,0,0,0), Color(0,0,0,0.72), false)

func _grad(rect: Rect2, c0: Color, c1: Color, vert: bool) -> void:
	var g := Gradient.new(); g.set_color(0,c0); g.set_color(1,c1)
	var t := GradientTexture2D.new()
	t.gradient = g; t.fill = GradientTexture2D.FILL_LINEAR
	t.fill_from = Vector2(0,0); t.fill_to = Vector2(0,1) if vert else Vector2(1,0)
	t.width = 2; t.height = 2
	var tr := TextureRect.new()
	tr.texture = t; tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position = rect.position; tr.size = rect.size
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE; tr.z_index = -4
	add_child(tr)

func _on_play() -> void:
	if GameManager.is_level_unlocked(_cur):
		GameManager.start_level(_cur)

func _input(e: InputEvent) -> void:
	if e is InputEventKey and (e as InputEventKey).pressed:
		match (e as InputEventKey).keycode:
			KEY_LEFT, KEY_A:  _nav(-1)
			KEY_RIGHT, KEY_D: _nav(1)
			KEY_ENTER, KEY_SPACE: _on_play()
