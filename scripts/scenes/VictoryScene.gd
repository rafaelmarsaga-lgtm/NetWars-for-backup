extends Control

## ============================================================
## VictoryScene.gd  —  NetWars
## Shows win/lose result, PROTO learning summary, and options.
## ============================================================

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var vp: Vector2 = Vector2(get_viewport_rect().size)
	var won := GameManager.last_battle_won
	var lid: int = GameManager.player_data.get("current_level", 1)
	var ld: Dictionary = LevelDatabase.get_level(lid)

	# Background — green tint for win, red for loss
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.10, 0.05) if won else Color(0.10, 0.03, 0.03)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Subtle scanline overlay
	var scan := ColorRect.new()
	scan.color = Color(0.0, 0.0, 0.0, 0.12)
	scan.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(scan)

	# ---- Big result ----
	var result := Label.new()
	result.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result.position = Vector2(0, 20)
	result.size = Vector2(vp.x, 90)
	add_child(result)
	if won:
		result.text = "🎉  THREAT NEUTRALISED!"
		result.add_theme_font_size_override("font_size", 52)
		result.add_theme_color_override("font_color", Color(0.0, 1.0, 0.45))
	else:
		result.text = "💔  SECURITY BREACHED"
		result.add_theme_font_size_override("font_size", 46)
		result.add_theme_color_override("font_color", Color(1.0, 0.22, 0.22))

	# Level name
	var lname := Label.new()
	lname.text = "Day %d — %s" % [lid, ld.get("name", "")]
	lname.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lname.position = Vector2(0, 112)
	lname.size = Vector2(vp.x, 32)
	lname.add_theme_font_size_override("font_size", 22)
	lname.add_theme_color_override("font_color", Color(0.65, 0.8, 1.0))
	add_child(lname)

	# ---- PROTO message panel ----
	var ps := StyleBoxFlat.new()
	ps.bg_color = Color(0.06, 0.11, 0.22)
	ps.border_color = Color(0.0, 0.55, 1.0)
	ps.set_border_width_all(2)
	ps.set_corner_radius_all(12)
	ps.content_margin_left = 12; ps.content_margin_right = 12
	ps.content_margin_top = 10;  ps.content_margin_bottom = 10

	var proto_panel := PanelContainer.new()
	proto_panel.add_theme_stylebox_override("panel", ps)
	proto_panel.position = Vector2(vp.x / 2.0 - 370, 152)
	proto_panel.size = Vector2(740, 160)
	add_child(proto_panel)

	var phbox := HBoxContainer.new()
	phbox.add_theme_constant_override("separation", 12)
	proto_panel.add_child(phbox)

	var picon := Label.new()
	picon.text = "🤖"
	picon.add_theme_font_size_override("font_size", 52)
	picon.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	picon.custom_minimum_size = Vector2(70, 70)
	phbox.add_child(picon)

	var prtl := RichTextLabel.new()
	prtl.bbcode_enabled = true
	prtl.add_theme_font_size_override("normal_font_size", 14)
	prtl.add_theme_color_override("default_color", Color(0.9, 0.95, 1.0))
	prtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prtl.scroll_active = false
	prtl.fit_content = false

	var proto_msg: String = str(ld.get("victory_message", "")) if won else str(ld.get("defeat_message", ""))
	prtl.text = "[b][color=#00ccff]PROTO:[/color][/b]  " + (proto_msg as String)
	phbox.add_child(prtl)

	# ---- Learning summary ----
	var ls := StyleBoxFlat.new()
	ls.bg_color = Color(0.04, 0.14, 0.08) if won else Color(0.14, 0.05, 0.05)
	ls.border_color = Color(0.0, 0.62, 0.32) if won else Color(0.72, 0.18, 0.18)
	ls.set_border_width_all(2)
	ls.set_corner_radius_all(10)
	ls.content_margin_left = 14; ls.content_margin_right = 14
	ls.content_margin_top = 10;  ls.content_margin_bottom = 10

	var learn_panel := PanelContainer.new()
	learn_panel.add_theme_stylebox_override("panel", ls)
	learn_panel.position = Vector2(vp.x / 2.0 - 370, 326)
	learn_panel.size = Vector2(740, 100)
	add_child(learn_panel)

	var lrtl := RichTextLabel.new()
	lrtl.bbcode_enabled = true
	lrtl.add_theme_font_size_override("normal_font_size", 13)
	lrtl.fit_content = false
	lrtl.scroll_active = false
	lrtl.size = Vector2(714, 80)
	lrtl.text = "[b][color=#00dd88]📚  KEY LEARNING:[/color][/b]  " + (ld.get("learning_summary", "") as String)
	learn_panel.add_child(lrtl)

	# ---- Stats row ----
	var score: int = GameManager.player_data.get("score", 0)
	var completed: int = (GameManager.player_data.get("completed_levels", []) as Array).size()
	var hp_left: int = GameManager.player_data.get("current_health", 0)

	var stats_lbl := Label.new()
	stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_lbl.position = Vector2(0, 440)
	stats_lbl.size = Vector2(vp.x, 28)
	stats_lbl.add_theme_font_size_override("font_size", 16)
	add_child(stats_lbl)
	if won:
		stats_lbl.text = "Health Remaining: %d   |   Total Score: %d   |   Days Completed: %d / 10" % [
			hp_left, score, completed]
		stats_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.0))
	else:
		stats_lbl.text = "Keep learning — every attempt builds real knowledge! Score: %d" % score
		stats_lbl.add_theme_color_override("font_color", Color(0.8, 0.6, 0.6))

	# Progress bar across all levels
	if won:
		var prog_bg := ColorRect.new()
		prog_bg.color = Color(0.1, 0.1, 0.15)
		prog_bg.position = Vector2(vp.x / 2.0 - 370, 474)
		prog_bg.size = Vector2(740, 14)
		add_child(prog_bg)

		var prog_fill := ColorRect.new()
		prog_fill.color = Color(0.0, 0.75, 0.35)
		prog_fill.position = Vector2(vp.x / 2.0 - 370, 474)
		prog_fill.size = Vector2(740 * (float(completed) / float(LevelDatabase.TOTAL_LEVELS)), 14)
		add_child(prog_fill)

		var prog_lbl := Label.new()
		prog_lbl.text = "Career Progress: %d / %d days" % [completed, LevelDatabase.TOTAL_LEVELS]
		prog_lbl.add_theme_font_size_override("font_size", 11)
		prog_lbl.add_theme_color_override("font_color", Color(0.55, 0.75, 0.55))
		prog_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		prog_lbl.position = Vector2(0, 491)
		prog_lbl.size = Vector2(vp.x, 18)
		add_child(prog_lbl)

	# ---- Action buttons ----
	var btn_y := 518.0 if won else 500.0
	var btns  := HBoxContainer.new()
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	btns.add_theme_constant_override("separation", 18)
	btns.position = Vector2(vp.x / 2.0 - 300, btn_y)
	btns.size = Vector2(600, 60)
	add_child(btns)

	_btn(btns, "🔄  Retry Day", Color(0.35, 0.12, 0.0),
		func(): GameManager.start_level(lid))

	if won:
		var next_id := lid + 1
		if next_id <= LevelDatabase.TOTAL_LEVELS and GameManager.is_level_unlocked(next_id):
			_btn(btns, "▶  Next Day", Color(0.0, 0.36, 0.16),
				func(): GameManager.start_level(next_id))

	_btn(btns, "🗺  Day Select", Color(0.08, 0.15, 0.35),
		func(): GameManager.go_to_level_select())

	_btn(btns, "🏠  Main Menu", Color(0.06, 0.10, 0.22),
		func(): GameManager.go_to_main_menu())

	# ---- Tip of the level ----
	var tip_lbl := Label.new()
	tip_lbl.text = str(ld.get("tip", ""))
	tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip_lbl.position = Vector2(0, vp.y - 42)
	tip_lbl.size = Vector2(vp.x, 36)
	tip_lbl.add_theme_font_size_override("font_size", 14)
	tip_lbl.add_theme_color_override("font_color", Color(0.75, 0.92, 0.62))
	tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	add_child(tip_lbl)

	# All levels complete special banner
	if won and completed >= LevelDatabase.TOTAL_LEVELS:
		_show_champion_banner(vp)

func _btn(parent: Control, txt: String, col: Color, cb: Callable) -> Button:
	var b := Button.new()
	b.text = txt
	b.custom_minimum_size = Vector2(162, 52)
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color.WHITE)
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = col.lightened(0.3)
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)
	b.add_theme_stylebox_override("normal", s)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _show_champion_banner(vp: Vector2) -> void:
	var banner_s := StyleBoxFlat.new()
	banner_s.bg_color = Color(0.55, 0.4, 0.0)
	banner_s.border_color = Color(1.0, 0.85, 0.0)
	banner_s.set_border_width_all(3)
	banner_s.set_corner_radius_all(14)

	var banner := PanelContainer.new()
	banner.add_theme_stylebox_override("panel", banner_s)
	banner.position = Vector2(vp.x / 2.0 - 300, 592)
	banner.size = Vector2(600, 70)
	banner.z_index = 10
	add_child(banner)

	var bl := RichTextLabel.new()
	bl.bbcode_enabled = true
	bl.text = "[center][b][color=#ffd700]🏆  NETWARS CHAMPION!  🏆[/color][/b]\nYou completed all 10 days at CyberShield Corp! Share your knowledge — teach others these real defences![/center]"
	bl.add_theme_font_size_override("normal_font_size", 15)
	bl.fit_content = false
	bl.scroll_active = false
	bl.size = Vector2(578, 68)
	banner.add_child(bl)
