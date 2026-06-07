extends Control

## ============================================================
## MainMenu.gd — NetWars  (Concept Art Layout)
##
## Layout (1280×720):
##   · Full-screen matrix-green rain + vignette
##   · "NETWARS" title centred at top  (single line, huge)
##   · "> DEFEND. RESPOND. SURVIVE. <"  tagline
##   · LEFT  col (x≈108): 7 stacked menu buttons
##   · RIGHT col (x≈790): PROTO robot image + dialog box
##   · Footer bar: "A CYBERSECURITY DECKBUILDING GAME"
##   · Top-right: version label
## ============================================================

# ── Pure matrix-green palette ─────────────────────────────────
const C_BG        := Color(0.018, 0.026, 0.018)   # near-black, slight green tint
const C_GREEN_HI  := Color(0.220, 1.000, 0.420)   # neon green  — title, active btns
const C_GREEN_MID := Color(0.000, 0.720, 0.260)   # border green
const C_GREEN_DIM := Color(0.000, 0.380, 0.130)   # inactive / dim
const C_BTN_ACT   := Color(0.000, 0.200, 0.075)   # highlighted button fill
const C_BTN_DARK  := Color(0.000, 0.042, 0.016)   # normal button fill
const C_BODY_TXT  := Color(0.660, 0.880, 0.700)   # readable body text
const C_DIALOG_BG := Color(0.000, 0.072, 0.030)   # PROTO dialog bg

# ── Animation ─────────────────────────────────────────────────
var _title_lbl:  Label
var _proto_rtl:  RichTextLabel
var _glitching:  bool  = false
var _glitch_t:   float = 0.0
var _dt:         float = 0.0

var _proto_full: String = ""
var _proto_cur:  String = ""
var _proto_acc:  float  = 0.0
const PROTO_SPD: float  = 26.0

var _rain_node:   Node
var _rain_origin: Vector2
var _para_cur:    Vector2 = Vector2.ZERO
var _para_tgt:    Vector2 = Vector2.ZERO

# ── Entry ─────────────────────────────────────────────────────
func _ready() -> void:
	_build_bg()
	_build_vignette()
	_build_title()
	_build_left_buttons()
	_build_proto_section()
	_build_footer()

func _process(delta: float) -> void:
	_dt = delta
	_animate_title()
	_tick_proto(delta)
	_tick_parallax(delta)

# ================================================================
#  BACKGROUND + RAIN
# ================================================================
func _build_bg() -> void:
	var bg := ColorRect.new()
	bg.color = C_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.z_index = -10
	add_child(bg)

	_rain_node = Node2D.new()
	_rain_node.set_script(load("res://scripts/scenes/RainEffect.gd"))
	_rain_node.z_index = -6
	add_child(_rain_node)
	await get_tree().process_frame
	_rain_origin = _rain_node.position

# ================================================================
#  VIGNETTE  (green-tinted dark edges for CRT feel)
# ================================================================
func _build_vignette() -> void:
	var vp := Vector2(get_viewport_rect().size)
	_grad(Rect2(0,          0,          vp.x, 170),        Color(0,0,0,0.95), Color(0,0,0,0),    true)
	_grad(Rect2(0, vp.y-120, vp.x, 120),                   Color(0,0,0,0),    Color(0,0,0,0.92), true)
	_grad(Rect2(0,          0,          110,      vp.y),    Color(0,0,0,0.80), Color(0,0,0,0),    false)
	_grad(Rect2(vp.x-110,   0,          110,      vp.y),    Color(0,0,0,0),    Color(0,0,0,0.80), false)

func _grad(rect: Rect2, c0: Color, c1: Color, vert: bool) -> void:
	var g := Gradient.new()
	g.set_color(0, c0); g.set_color(1, c1)
	var tex := GradientTexture2D.new()
	tex.gradient  = g
	tex.fill      = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0,0)
	tex.fill_to   = Vector2(0,1) if vert else Vector2(1,0)
	tex.width = 2; tex.height = 2
	var tr := TextureRect.new()
	tr.texture      = tex
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.position     = rect.position
	tr.size         = rect.size
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.z_index      = -4
	add_child(tr)

# ================================================================
#  TITLE  "NETWARS"
# ================================================================
func _build_title() -> void:
	var vp := Vector2(get_viewport_rect().size)

	_title_lbl = Label.new()
	_title_lbl.text = "NETWARS"
	_title_lbl.add_theme_font_size_override("font_size", 112)
	_title_lbl.add_theme_color_override("font_color", C_GREEN_HI)
	# Dark green outline — gives the pixel-block depth from concept art
	_title_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.30, 0.10))
	_title_lbl.add_theme_constant_override("outline_size", 50)
	# Green bloom shadow (offset 0,0 + big spread = glow)
	_title_lbl.add_theme_color_override("font_shadow_color",
		Color(C_GREEN_HI.r, C_GREEN_HI.g, C_GREEN_HI.b, 0.28))
	_title_lbl.add_theme_constant_override("shadow_outline_size", 24)
	_title_lbl.add_theme_constant_override("shadow_offset_x", 0)
	_title_lbl.add_theme_constant_override("shadow_offset_y", 0)
	_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_lbl.position = Vector2(0, 26)
	_title_lbl.size     = Vector2(vp.x, 135)
	add_child(_title_lbl)

	# Tagline
	var tag := Label.new()
	tag.text = ">  DEFEND.  RESPOND.  SURVIVE.  <"
	tag.add_theme_font_size_override("font_size", 15)
	tag.add_theme_color_override("font_color",
		Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.90))
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tag.position = Vector2(0, 167)
	tag.size     = Vector2(vp.x, 24)
	add_child(tag)

	# Version  (top-right)
	var ver := Label.new()
	ver.text = "v0.1.0"
	ver.add_theme_font_size_override("font_size", 13)
	ver.add_theme_color_override("font_color",
		Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.75))
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	ver.position = Vector2(vp.x - 115, 22)
	ver.size     = Vector2(103, 22)
	add_child(ver)

func _animate_title() -> void:
	if not is_instance_valid(_title_lbl): return
	var t := Time.get_ticks_msec() * 0.001
	var br := 0.86 + 0.14 * sin(t * 1.80)
	if not _glitching and randf() < 0.007:
		_glitching = true; _glitch_t = randf_range(0.04, 0.18)
	if _glitching:
		_glitch_t -= _dt
		br = randf_range(0.48, 1.10)
		if _glitch_t <= 0.0: _glitching = false
	_title_lbl.modulate = Color(br, br, br)

# ================================================================
#  LEFT BUTTON PANEL
# ================================================================
func _build_left_buttons() -> void:
	# Button definitions: [icon, label, suffix, active, callback]
	var defs: Array = [
		["▶",  "PLAY",            "»»", true,  _on_play    ],
		["📖", "TUTORIAL",        "",   false, _on_tutorial],
		["📚", "ENCYCLOPEDIA",    "",   false, _on_encycl  ],
		["⚙",  "SETTINGS",       "",   false, _on_settings],
		["👤", "CREDITS",         "",   false, _on_credits ],
		["🔄", "RESET PROGRESS",  "",   false, _on_reset   ],
		["📤", "QUIT",            "",   false, _on_quit    ],
	]
	var btn_h   := 52.0
	var btn_gap := 8.0
	var start_y := 208.0

	for i in range(defs.size()):
		var d: Array  = defs[i]
		var y := start_y + float(i) * (btn_h + btn_gap)
		_make_btn(d[0], d[1], d[2], y, d[3], d[4])

func _make_btn(icon: String, label: String, suffix: String,
			   y: float, active: bool, cb: Callable) -> void:
	# Style
	var ps := StyleBoxFlat.new()
	ps.bg_color     = C_BTN_ACT if active else C_BTN_DARK
	ps.border_color = C_GREEN_HI if active \
					else Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.65)
	ps.set_border_width_all(1)
	if active: ps.border_width_left = 3
	ps.set_corner_radius_all(2)

	var hs := StyleBoxFlat.new()
	hs.bg_color     = C_BTN_ACT.lightened(0.14) if active \
					else Color(C_GREEN_DIM.r * 0.4, C_GREEN_DIM.g * 0.4, C_GREEN_DIM.b * 0.4)
	hs.border_color = C_GREEN_HI
	hs.set_border_width_all(1)
	hs.border_width_left = 3
	hs.set_corner_radius_all(2)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", ps)
	panel.position = Vector2(108.0, y)
	panel.size     = Vector2(362.0, 52.0)
	add_child(panel)

	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	panel.add_child(hb)

	# Padding
	var pad := Control.new(); pad.custom_minimum_size = Vector2(8, 0)
	hb.add_child(pad)

	# Icon
	var ic := Label.new()
	ic.text = icon
	ic.add_theme_font_size_override("font_size", 16)
	ic.add_theme_color_override("font_color",
		C_GREEN_HI if active else C_GREEN_DIM)
	ic.vertical_alignment  = VERTICAL_ALIGNMENT_CENTER
	ic.custom_minimum_size = Vector2(22, 0)
	hb.add_child(ic)

	# Label text
	var tl := Label.new()
	tl.text = label
	tl.add_theme_font_size_override("font_size", 15)
	tl.add_theme_color_override("font_color",
		C_GREEN_HI if active else C_BODY_TXT)
	tl.vertical_alignment     = VERTICAL_ALIGNMENT_CENTER
	tl.size_flags_horizontal  = Control.SIZE_EXPAND_FILL
	hb.add_child(tl)

	# Suffix  ">>"  for active button
	if suffix != "":
		var sf := Label.new()
		sf.text = suffix
		sf.add_theme_font_size_override("font_size", 15)
		sf.add_theme_color_override("font_color", C_GREEN_HI)
		sf.vertical_alignment  = VERTICAL_ALIGNMENT_CENTER
		sf.custom_minimum_size = Vector2(28, 0)
		hb.add_child(sf)

	var pad2 := Control.new(); pad2.custom_minimum_size = Vector2(8, 0)
	hb.add_child(pad2)

	# Hover
	panel.mouse_entered.connect(func():
		panel.add_theme_stylebox_override("panel", hs))
	panel.mouse_exited.connect(func():
		panel.add_theme_stylebox_override("panel", ps))
	panel.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton \
		and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
		and (ev as InputEventMouseButton).pressed:
			cb.call())

# ================================================================
#  PROTO SECTION  (right side)
# ================================================================
func _build_proto_section() -> void:
	var vp := Vector2(get_viewport_rect().size)

	# ── Dialog box (lower-right) ─────────────────────────────
	var dlg_w := 384.0
	var dlg_h := 150.0
	var dlg_x := vp.x - dlg_w - 40.0
	var dlg_y := vp.y - dlg_h - 70.0

	# ── Robot image sits ABOVE the dialog, larger & fully visible ─
	var img_w  := 400.0
	var img_h  := 250.0
	var img_x  := dlg_x + dlg_w - img_w - 6.0     # right-aligned over the box
	var img_y  := dlg_y - img_h + 58.0            # slight overlap with dialog top

	var proto_tex: Texture2D = null
	if ResourceLoader.exists("res://assets/proto.png"):
		proto_tex = load("res://assets/proto.png")

	if proto_tex != null:
		var img := TextureRect.new()
		img.texture      = proto_tex
		img.expand_mode  = TextureRect.EXPAND_IGNORE_SIZE        # respect explicit size
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		img.position     = Vector2(img_x, img_y)
		img.size         = Vector2(img_w, img_h)
		img.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(img)
	else:
		var fb := Label.new()
		fb.text = "🤖"
		fb.add_theme_font_size_override("font_size", 96)
		fb.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fb.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
		fb.position = Vector2(img_x, img_y)
		fb.size     = Vector2(img_w, img_h)
		add_child(fb)

	var ds := StyleBoxFlat.new()
	ds.bg_color           = C_DIALOG_BG
	ds.border_color       = Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.82)
	ds.set_border_width_all(1)
	ds.border_width_top   = 2
	ds.set_corner_radius_all(2)
	ds.content_margin_left   = 14
	ds.content_margin_right  = 14
	ds.content_margin_top    = 10
	ds.content_margin_bottom = 10

	var dlg := PanelContainer.new()
	dlg.add_theme_stylebox_override("panel", ds)
	dlg.position = Vector2(dlg_x, dlg_y)
	dlg.size     = Vector2(dlg_w, dlg_h)
	add_child(dlg)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	dlg.add_child(vbox)

	# "PROTO" header label
	var hdr := Label.new()
	hdr.text = "PROTO"
	hdr.add_theme_font_size_override("font_size", 15)
	hdr.add_theme_color_override("font_color", C_GREEN_HI)
	vbox.add_child(hdr)

	# Thin divider
	var div := ColorRect.new()
	div.color             = Color(C_GREEN_MID.r, C_GREEN_MID.g, C_GREEN_MID.b, 0.38)
	div.custom_minimum_size = Vector2(0, 1)
	vbox.add_child(div)

	# Typing body text
	_proto_rtl = RichTextLabel.new()
	_proto_rtl.bbcode_enabled   = true
	_proto_rtl.fit_content      = false
	_proto_rtl.scroll_active    = false
	_proto_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_proto_rtl.add_theme_font_size_override("normal_font_size", 14)
	_proto_rtl.add_theme_color_override("default_color", C_BODY_TXT)
	_proto_rtl.text = "▌"
	vbox.add_child(_proto_rtl)

	# Set PROTO's message based on player progress
	var done: Array = GameManager.player_data.get("completed_levels", [])
	var score: int  = GameManager.player_data.get("score", 0)
	if done.size() == 0:
		_proto_full = "Welcome, new recruit!\nCyber threats are evolving.\nLet's build your defense."
	elif done.size() >= 8:
		_proto_full = "LEGENDARY status unlocked!\nAll missions complete, Champion.\nThe network is safer because of you."
	else:
		_proto_full = "Welcome back, Agent.\nMissions: %d / 8  |  Score: %d\nKeep fighting — threats never sleep." \
					  % [done.size(), score]

func _tick_proto(delta: float) -> void:
	if not is_instance_valid(_proto_rtl): return
	if _proto_cur.length() >= _proto_full.length(): return
	_proto_acc += delta * PROTO_SPD
	var nl := mini(int(_proto_acc), _proto_full.length())
	if nl != _proto_cur.length():
		_proto_cur = _proto_full.substr(0, nl)
		var cur := "▌" if (Time.get_ticks_msec() / 320) % 2 == 0 else " "
		_proto_rtl.text = _proto_cur + cur

# ================================================================
#  FOOTER BAR
# ================================================================
func _build_footer() -> void:
	var vp := Vector2(get_viewport_rect().size)

	var line := ColorRect.new()
	line.color    = Color(C_GREEN_DIM.r, C_GREEN_DIM.g, C_GREEN_DIM.b, 0.32)
	line.position = Vector2(0, vp.y - 34)
	line.size     = Vector2(vp.x, 1)
	add_child(line)

	var foot := Label.new()
	foot.text = "A CYBERSECURITY DECKBUILDING GAME"
	foot.add_theme_font_size_override("font_size", 12)
	foot.add_theme_color_override("font_color",
		Color(C_GREEN_DIM.r, C_GREEN_DIM.g, C_GREEN_DIM.b, 0.72))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.position = Vector2(0, vp.y - 26)
	foot.size     = Vector2(vp.x, 20)
	add_child(foot)

# ================================================================
#  MOUSE PARALLAX  (rain drifts opposite to mouse)
# ================================================================
func _tick_parallax(delta: float) -> void:
	if not is_instance_valid(_rain_node): return
	var vp   := Vector2(get_viewport_rect().size)
	var norm := (get_viewport().get_mouse_position() - vp * 0.5) / (vp * 0.5)
	norm = norm.clamp(Vector2(-1,-1), Vector2(1,1))
	_para_tgt = norm * 10.0
	_para_cur = _para_cur.lerp(_para_tgt, 5.0 * delta)
	_rain_node.position = _rain_origin + _para_cur * -1.0

# ================================================================
#  CALLBACKS
# ================================================================
func _on_play() -> void:
	GameManager.go_to_level_select()

func _on_tutorial() -> void:
	var d := AcceptDialog.new()
	d.title = "How to Play — NetWars"
	d.dialog_text = _HOW_TEXT
	add_child(d); d.popup_centered(Vector2(640, 540))

func _on_encycl() -> void:   _soon("Encyclopedia")

func _on_reset() -> void:
	var d := ConfirmationDialog.new()
	d.title = "Reset Progress"
	d.dialog_text = "Reset ALL progress and start from Day 1?\nThis cannot be undone, Agent."
	d.confirmed.connect(func():
		GameManager.reset_progress()
		get_tree().reload_current_scene()
	)
	add_child(d)
	d.popup_centered(Vector2(380, 170))

func _on_settings() -> void:
	var d := AcceptDialog.new()
	d.title = "Settings"
	d.dialog_text = "Settings panel coming in v0.2!\n\n• Window resizes freely\n• Progress auto-saves after every mission\n• Reset available from main menu"
	add_child(d); d.popup_centered(Vector2(420, 200))

func _on_credits() -> void:
	var d := AcceptDialog.new()
	d.title = "Credits — NetWars"
	d.dialog_text = \
		"NetWars — A Cybersecurity Education Deck-Builder\n\n" + \
		"━━━━━━━━━━━━━━━━━━━━━━━━━━\n\n" + \
		"Game Design & Development\n  Your Team\n\n" + \
		"Cybersecurity Content\n  Based on NIST, OWASP & SANS frameworks\n\n" + \
		"AI Companion\n  PROTO\n\n" + \
		"Engine\n  Godot 4.6 (open source)\n\n" + \
		"\"The best firewall is an educated user.\""
	add_child(d); d.popup_centered(Vector2(480, 380))

func _on_quit() -> void:
	get_tree().quit()

func _soon(feature: String) -> void:
	var d := AcceptDialog.new()
	d.title = feature
	d.dialog_text = "%s is coming in a future update!\n\nStay tuned, Agent." % feature
	add_child(d); d.popup_centered(Vector2(340, 150))

const _HOW_TEXT := """HOW TO PLAY — NETWARS
━━━━━━━━━━━━━━━━━━━━━━━━━━

GOAL
Fight real cybersecurity threats with knowledge-based cards.
Reduce enemy Threat Level to 0 to win the mission!

CARDS & ENERGY
 * Draw 5 cards each turn
 * 3 Energy per turn to play cards
 * Right card for the threat = maximum damage
 * Wrong cards deal less — PROTO explains why

TRAP CARDS
 * Represent bad security habits — they HURT YOU
 * They teach you what NOT to do in real life

PROTO — YOUR AI GUIDE
 * Comments on every card played
 * Hover any card for a real-world security tip

BATTLE FLOW
 1. Your turn — play cards from hand
 2. Enemy turn — threat attacks automatically
 3. Repeat until one side hits 0 HP

THE REAL GOAL
Win or lose, you gain skills that protect
you and everyone around you."""
