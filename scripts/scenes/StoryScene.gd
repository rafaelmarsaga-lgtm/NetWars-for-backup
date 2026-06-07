extends Control

## ============================================================
## StoryScene.gd — NetWars
## PROTO narrates the scenario before each battle.
## Green CRT theme over the office background, with the real
## PROTO and enemy character art.
## ============================================================

# Palette (matrix green)
const C_GREEN_HI  := Color(0.22, 1.00, 0.42)
const C_GREEN_MID := Color(0.00, 0.78, 0.30)
const C_GREEN_DIM := Color(0.00, 0.42, 0.15)
const C_DIALOG_BG := Color(0.0, 0.06, 0.025, 0.82)
const C_BODY      := Color(0.80, 0.96, 0.82)

var _lines: Array = []
var _idx: int = 0
var _story_lbl: RichTextLabel
var _continue_btn: Button
var _counter_lbl: Label

func _ready() -> void:
	var ld: Dictionary = GameManager.current_level_data
	if ld.is_empty():
		ld = LevelDatabase.get_level(1)
	_lines = ld.get("story", ["Incoming threat detected! Prepare to defend!"])
	_build_ui(ld)
	_show_line(0)

# ------------------------------------------------------------------ #
func _build_ui(ld: Dictionary) -> void:
	var vp: Vector2 = Vector2(get_viewport_rect().size)

	# ---- Office background ----
	var base := ColorRect.new()
	base.color = Color(0.03, 0.05, 0.04)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	if ResourceLoader.exists("res://assets/office_bg.jpeg"):
		var office := TextureRect.new()
		office.texture = load("res://assets/office_bg.jpeg")
		office.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		office.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		office.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		office.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(office)
		var shade := ColorRect.new()
		shade.color = Color(0.01, 0.04, 0.02, 0.55)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)

	# ---- Title ----
	var lvl_lbl := Label.new()
	lvl_lbl.text = "DAY %d  —  %s" % [ld.get("id", 1), ld.get("name", "Mission")]
	lvl_lbl.add_theme_font_size_override("font_size", 30)
	lvl_lbl.add_theme_color_override("font_color", C_GREEN_HI)
	lvl_lbl.add_theme_color_override("font_outline_color", Color(0, 0.25, 0.08))
	lvl_lbl.add_theme_constant_override("outline_size", 4)
	lvl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lvl_lbl.position = Vector2(0, 12)
	lvl_lbl.size = Vector2(vp.x, 44)
	add_child(lvl_lbl)

	# Underline
	var rule := ColorRect.new()
	rule.color = Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.6)
	rule.position = Vector2(40, 60)
	rule.size = Vector2(vp.x - 80, 1)
	add_child(rule)

	var sub_lbl := Label.new()
	sub_lbl.text = ld.get("subtitle", "")
	sub_lbl.add_theme_font_size_override("font_size", 16)
	sub_lbl.add_theme_color_override("font_color", Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.95))
	sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub_lbl.position = Vector2(0, 68)
	sub_lbl.size = Vector2(vp.x, 24)
	add_child(sub_lbl)

	var diff_lbl := Label.new()
	diff_lbl.text = "Difficulty: %s" % ld.get("difficulty", "?")
	diff_lbl.add_theme_font_size_override("font_size", 13)
	diff_lbl.add_theme_color_override("font_color", ld.get("difficulty_color", Color.WHITE))
	diff_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	diff_lbl.position = Vector2(vp.x - 240, 70)
	diff_lbl.size = Vector2(228, 22)
	add_child(diff_lbl)

	var ver := Label.new()
	ver.text = "v0.1.0"
	ver.add_theme_font_size_override("font_size", 12)
	ver.add_theme_color_override("font_color", Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.7))
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ver.position = Vector2(vp.x - 80, 14)
	ver.size = Vector2(68, 18)
	add_child(ver)

	var cy := vp.y / 2.0 - 30.0

	# ---- PROTO portrait (left) ----
	var port_w := 150.0
	var port_h := 150.0
	_portrait("res://assets/proto.png", Vector2(40, cy - port_h / 2.0),
		Vector2(port_w, port_h), C_GREEN_MID, "🤖")
	_portrait_label("PROTO", Vector2(40, cy + port_h / 2.0 + 4), port_w, C_GREEN_HI)

	# ---- Enemy portrait (right) ----
	var enemy_data: Dictionary = ld.get("enemy", {})
	_portrait("res://assets/enemy_monitor.png",
		Vector2(vp.x - 40 - port_w, cy - port_h / 2.0),
		Vector2(port_w, port_h), Color(0.85, 0.2, 0.2), "⚠️")
	_portrait_label(enemy_data.get("name", "Unknown Threat"),
		Vector2(vp.x - 40 - port_w, cy + port_h / 2.0 + 4), port_w, Color(0.95, 0.45, 0.45))

	# ---- Dialog box (center) ----
	var dlg_x := 40.0 + port_w + 24.0
	var dlg_w := vp.x - 2.0 * (40.0 + port_w + 24.0)
	var dlg_h := 230.0
	var dlg_y := cy - dlg_h / 2.0

	var ds := StyleBoxFlat.new()
	ds.bg_color = C_DIALOG_BG
	ds.border_color = C_GREEN_HI
	ds.set_border_width_all(2)
	ds.set_corner_radius_all(10)
	ds.content_margin_left = 18
	ds.content_margin_right = 18
	ds.content_margin_top = 14
	ds.content_margin_bottom = 14

	var dialog := PanelContainer.new()
	dialog.add_theme_stylebox_override("panel", ds)
	dialog.position = Vector2(dlg_x, dlg_y)
	dialog.size = Vector2(dlg_w, dlg_h)
	add_child(dialog)

	_story_lbl = RichTextLabel.new()
	_story_lbl.bbcode_enabled = true
	_story_lbl.add_theme_font_size_override("normal_font_size", 17)
	_story_lbl.add_theme_color_override("default_color", C_BODY)
	_story_lbl.fit_content = false
	_story_lbl.scroll_active = false
	dialog.add_child(_story_lbl)

	# ---- Counter ----
	_counter_lbl = Label.new()
	_counter_lbl.add_theme_font_size_override("font_size", 14)
	_counter_lbl.add_theme_color_override("font_color", Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.85))
	_counter_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_counter_lbl.position = Vector2(vp.x / 2.0 - 60, vp.y - 96)
	_counter_lbl.size = Vector2(120, 22)
	add_child(_counter_lbl)

	# ---- Continue button (green) ----
	_continue_btn = Button.new()
	_continue_btn.text = "Next ▶"
	_continue_btn.custom_minimum_size = Vector2(180, 50)
	_continue_btn.position = Vector2(vp.x / 2.0 - 90, vp.y - 74)
	_continue_btn.add_theme_font_size_override("font_size", 18)
	_continue_btn.add_theme_color_override("font_color", C_GREEN_HI)
	var btn_s := StyleBoxFlat.new()
	btn_s.bg_color = Color(0.0, 0.16, 0.06, 0.85)
	btn_s.border_color = C_GREEN_HI
	btn_s.set_border_width_all(2)
	btn_s.set_corner_radius_all(8)
	var btn_h := btn_s.duplicate() as StyleBoxFlat
	btn_h.bg_color = Color(0.0, 0.28, 0.10, 0.9)
	_continue_btn.add_theme_stylebox_override("normal", btn_s)
	_continue_btn.add_theme_stylebox_override("hover", btn_h)
	_continue_btn.pressed.connect(_on_continue)
	add_child(_continue_btn)

	# ---- Skip button ----
	var skip_btn := Button.new()
	skip_btn.text = "Skip Story ⏭"
	skip_btn.custom_minimum_size = Vector2(140, 38)
	skip_btn.position = Vector2(vp.x - 158, vp.y - 60)
	skip_btn.add_theme_font_size_override("font_size", 13)
	skip_btn.add_theme_color_override("font_color", Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.9))
	var sk_s := StyleBoxFlat.new()
	sk_s.bg_color = Color(0.0, 0.10, 0.04, 0.8)
	sk_s.border_color = Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.6)
	sk_s.set_border_width_all(1)
	sk_s.set_corner_radius_all(4)
	skip_btn.add_theme_stylebox_override("normal", sk_s)
	skip_btn.pressed.connect(_on_skip)
	add_child(skip_btn)

	var hint := Label.new()
	hint.text = "[Space / Enter] to continue"
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(C_GREEN_DIM.r, C_GREEN_DIM.g, C_GREEN_DIM.b, 0.9))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.position = Vector2(vp.x / 2.0 - 110, vp.y - 22)
	hint.size = Vector2(220, 18)
	add_child(hint)

# ------------------------------------------------------------------ #
func _portrait(res: String, pos: Vector2, size: Vector2, border: Color, fallback: String) -> void:
	# Border frame (fixed size — Panel, NOT a container that auto-sizes to texture)
	var frame := Panel.new()
	var fs := StyleBoxFlat.new()
	fs.bg_color = Color(0.0, 0.05, 0.02, 0.55)
	fs.border_color = border
	fs.set_border_width_all(2)
	fs.set_corner_radius_all(6)
	frame.add_theme_stylebox_override("panel", fs)
	frame.position = pos
	frame.size = size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(frame)

	if ResourceLoader.exists(res):
		var img := TextureRect.new()
		img.texture = load(res)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE          # respect explicit size
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.position = pos + Vector2(6, 6)
		img.size = size - Vector2(12, 12)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(img)
	else:
		var fb := Label.new()
		fb.text = fallback
		fb.add_theme_font_size_override("font_size", 60)
		fb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fb.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fb.position = pos
		fb.size = size
		add_child(fb)

func _portrait_label(txt: String, pos: Vector2, w: float, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", 13)
	lbl.add_theme_color_override("font_color", col)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.position = pos
	lbl.size = Vector2(w, 40)
	add_child(lbl)

# ------------------------------------------------------------------ #
func _show_line(idx: int) -> void:
	_idx = idx
	var text: String = _lines[idx]
	if idx == 0:
		_story_lbl.text = "[color=#ff6b5c]🖥  %s[/color]" % text
	else:
		_story_lbl.text = "[color=#3bff6e][b]PROTO:[/b][/color]  [color=#cdf4d0]%s[/color]" % text
	_counter_lbl.text = "%d / %d" % [idx + 1, _lines.size()]
	_continue_btn.text = "▶  ENTER BATTLE!" if idx >= _lines.size() - 1 else "Next ▶"

func _on_continue() -> void:
	if _idx >= _lines.size() - 1:
		GameManager.go_to_battle()
	else:
		_show_line(_idx + 1)

func _on_skip() -> void:
	GameManager.go_to_battle()

func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed:
		var kc := (event as InputEventKey).keycode
		if kc == KEY_SPACE or kc == KEY_ENTER or kc == KEY_KP_ENTER:
			_on_continue()
