extends Control

## ============================================================
## LevelSelect.gd  —  NetWars
## Grid of all 8 missions. Shows difficulty, status, icon.
## ============================================================

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	var vp: Vector2 = Vector2(get_viewport_rect().size)

	# Background
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.07, 0.14)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Header
	var hdr := Label.new()
	hdr.text = "SELECT YOUR MISSION"
	hdr.add_theme_font_size_override("font_size", 36)
	hdr.add_theme_color_override("font_color", Color(0.0, 0.82, 1.0))
	hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hdr.position = Vector2(0, 18)
	hdr.size = Vector2(vp.x, 50)
	add_child(hdr)

	# Sub-header: score and progress
	var completed: Array = GameManager.player_data.get("completed_levels", [])
	var sub := Label.new()
	sub.text = "Missions Completed: %d / 8   |   Security Score: %d" % [
		completed.size(), GameManager.player_data.get("score", 0)
	]
	sub.add_theme_font_size_override("font_size", 15)
	sub.add_theme_color_override("font_color", Color(1.0, 0.85, 0.0))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(0, 62)
	sub.size = Vector2(vp.x, 26)
	add_child(sub)

	# ---- Level card grid ----
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 18)

	# Centre the grid: 4 cards × 240 wide + 3 × 18 gap = 1014
	var grid_w: int = 4 * 240 + 3 * 18
	grid.position = Vector2((vp.x - grid_w) / 2.0, 100)
	grid.size = Vector2(grid_w, 500)
	add_child(grid)

	for i in range(1, LevelDatabase.TOTAL_LEVELS + 1):
		_make_level_card(grid, i)

	# Back button
	var back := Button.new()
	back.text = "← Back to Menu"
	back.custom_minimum_size = Vector2(190, 42)
	back.position = Vector2(18, vp.y - 58)
	back.add_theme_font_size_override("font_size", 15)
	back.pressed.connect(func(): GameManager.go_to_main_menu())
	add_child(back)

	# PROTO tip
	var tip_style := StyleBoxFlat.new()
	tip_style.bg_color = Color(0.06, 0.10, 0.20)
	tip_style.border_color = Color(0.0, 0.5, 0.9)
	tip_style.set_border_width_all(1)
	tip_style.set_corner_radius_all(8)

	var tip_panel := PanelContainer.new()
	tip_panel.add_theme_stylebox_override("panel", tip_style)
	tip_panel.position = Vector2(vp.x / 2.0 - 300, vp.y - 62)
	tip_panel.size = Vector2(600, 46)
	add_child(tip_panel)

	var tip_lbl := Label.new()
	tip_lbl.text = "🤖  PROTO: Complete every level to become a Net Wars Champion! Each mission teaches real skills."
	tip_lbl.add_theme_font_size_override("font_size", 13)
	tip_lbl.add_theme_color_override("font_color", Color(0.75, 0.9, 1.0))
	tip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	tip_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip_panel.add_child(tip_lbl)

func _make_level_card(parent: Container, lvl: int) -> void:
	var ld: Dictionary = LevelDatabase.get_level(lvl)
	var is_unlocked := GameManager.is_level_unlocked(lvl)
	var is_done     := GameManager.is_level_completed(lvl)

	# Card panel style
	var s := StyleBoxFlat.new()
	if is_done:
		s.bg_color = Color(0.02, 0.18, 0.06)
		s.border_color = Color(0.0, 0.78, 0.3)
	elif is_unlocked:
		s.bg_color = Color(0.05, 0.11, 0.24)
		s.border_color = Color(0.0, 0.58, 1.0)
	else:
		s.bg_color = Color(0.08, 0.09, 0.12)
		s.border_color = Color(0.22, 0.22, 0.28)
	s.set_border_width_all(2)
	s.set_corner_radius_all(10)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(240, 148)
	card.add_theme_stylebox_override("panel", s)
	parent.add_child(card)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	card.add_child(vbox)

	# Top row: number + icon
	var top := HBoxContainer.new()
	top.add_theme_constant_override("separation", 6)
	vbox.add_child(top)

	var num := Label.new()
	num.text = "LEVEL %02d" % lvl
	num.add_theme_font_size_override("font_size", 11)
	num.add_theme_color_override("font_color", Color(0.5, 0.7, 1.0) if is_unlocked else Color(0.35, 0.35, 0.45))
	num.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(num)

	var icon := Label.new()
	icon.text = ld.get("icon", "🔒") if is_unlocked else "🔒"
	icon.add_theme_font_size_override("font_size", 20)
	top.add_child(icon)

	# Level name
	var name_lbl := Label.new()
	name_lbl.text = ld.get("name", "Unknown")
	name_lbl.add_theme_font_size_override("font_size", 15)
	name_lbl.add_theme_color_override("font_color",
		Color.WHITE if is_unlocked else Color(0.35, 0.35, 0.45))
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(name_lbl)

	# Subtitle
	var sub := Label.new()
	sub.text = ld.get("subtitle", "")
	sub.add_theme_font_size_override("font_size", 11)
	sub.add_theme_color_override("font_color",
		Color(0.55, 0.75, 1.0) if is_unlocked else Color(0.28, 0.28, 0.38))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(sub)

	# Difficulty badge
	var diff_row := HBoxContainer.new()
	vbox.add_child(diff_row)

	var diff := Label.new()
	diff.text = "🎯 " + ld.get("difficulty", "?")
	diff.add_theme_font_size_override("font_size", 11)
	diff.add_theme_color_override("font_color",
		ld.get("difficulty_color", Color.WHITE) if is_unlocked else Color(0.28, 0.28, 0.38))
	diff_row.add_child(diff)

	# Enemy name
	var enemy_lbl := Label.new()
	var enemy_name: String = (ld.get("enemy", {}) as Dictionary).get("name", "")
	enemy_lbl.text = "  vs  " + enemy_name if is_unlocked else ""
	enemy_lbl.add_theme_font_size_override("font_size", 10)
	enemy_lbl.add_theme_color_override("font_color", Color(1.0, 0.5, 0.5))
	enemy_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	enemy_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	diff_row.add_child(enemy_lbl)

	# Status row
	var status := Label.new()
	if is_done:
		status.text = "✅  COMPLETED"
		status.add_theme_color_override("font_color", Color(0.0, 1.0, 0.45))
	elif is_unlocked:
		status.text = "▶  PLAY NOW"
		status.add_theme_color_override("font_color", Color(0.0, 0.8, 1.0))
	else:
		status.text = "🔒  LOCKED — Complete previous level"
		status.add_theme_color_override("font_color", Color(0.38, 0.38, 0.5))
	status.add_theme_font_size_override("font_size", 12)
	vbox.add_child(status)

	# Interactivity for unlocked cards
	if is_unlocked:
		card.mouse_entered.connect(func():
			var hs := s.duplicate() as StyleBoxFlat
			hs.bg_color = hs.bg_color.lightened(0.12)
			hs.border_width_top = 3; hs.border_width_bottom = 3
			hs.border_width_left = 3; hs.border_width_right = 3
			card.add_theme_stylebox_override("panel", hs)
		)
		card.mouse_exited.connect(func():
			card.add_theme_stylebox_override("panel", s)
		)
		card.gui_input.connect(func(event: InputEvent):
			if event is InputEventMouseButton \
			and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
			and (event as InputEventMouseButton).pressed:
				GameManager.start_level(lvl)
		)
