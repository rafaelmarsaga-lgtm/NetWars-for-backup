extends Control

## ============================================================
## BattleScene.gd  —  NetWars
## Core gameplay: draw cards, play defences, defeat the threat.
## Cards are educational — the RIGHT defence = full damage.
## PROTO comments on every card played.
## ============================================================

# ------------------------------------------------------------------ #
# Battle state
# ------------------------------------------------------------------ #
var _player_hp:     int = 50
var _player_max_hp: int = 50
var _player_energy: int = 3
var _player_shield: int = 0

var _enemy_hp:      int = 60
var _enemy_max_hp:  int = 60
var _enemy_atk:     int = 8
var _enemy_def:     int = 0
var _atk_pattern:   Array = []
var _atk_idx:       int   = 0

var _level_data:    Dictionary = {}
var _threat_type:   String = ""

var _hand:    Array = []
var _deck:    Array = []
var _discard: Array = []

var _turn:          int  = 1
var _correct_plays: int  = 0
var _is_enemy_turn: bool = false
var _battle_over:   bool = false

# ------------------------------------------------------------------ #
# UI references (assigned in _build_ui)
# ------------------------------------------------------------------ #
var _hp_bar:        ProgressBar
var _hp_lbl:        Label
var _shield_lbl:    Label
var _energy_lbl:    Label
var _deck_lbl:      Label
var _ehp_bar:       ProgressBar
var _ehp_lbl:       Label
var _eatk_lbl:      Label
var _hand_box:      HBoxContainer
var _log_rtl:       RichTextLabel
var _end_btn:       Button
var _turn_lbl:      Label
var _tip_panel:     PanelContainer
var _tip_rtl:       RichTextLabel

const MAX_HAND := 7

# ================================================================== #
func _ready() -> void:
	_level_data = GameManager.current_level_data
	if _level_data.is_empty():
		_level_data = LevelDatabase.get_level(1)

	var ed: Dictionary = _level_data.get("enemy", {})
	_threat_type  = _level_data.get("threat_type", "unknown")
	_player_hp    = GameManager.player_data.get("current_health", 50)
	_player_max_hp = GameManager.player_data.get("max_health", 50)
	_enemy_hp     = ed.get("health", 60)
	_enemy_max_hp = ed.get("health", 60)
	_enemy_atk    = ed.get("base_attack", 8)
	_enemy_def    = ed.get("defense", 0)
	_atk_pattern  = ed.get("attack_pattern", ["basic"])

	_deck = CardDatabase.get_starting_deck(_level_data.get("id", 1))
	_deck.shuffle()

	_build_ui()
	_start_player_turn()

# ================================================================== #
#  UI CONSTRUCTION
# ================================================================== #
func _build_ui() -> void:
	var vp: Vector2 = Vector2(get_viewport_rect().size)
	var ed: Dictionary = _level_data.get("enemy", {})

	# ---- OFFICE BACKGROUND ----
	# Solid dark base (fallback / letterbox)
	var base := ColorRect.new()
	base.color = Color(0.04, 0.05, 0.08)
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	# Office photo background
	if ResourceLoader.exists("res://assets/office_bg.jpeg"):
		var office := TextureRect.new()
		office.texture = load("res://assets/office_bg.jpeg")
		office.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		office.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		office.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		office.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(office)
		# Darkening overlay so UI text stays readable
		var shade := ColorRect.new()
		shade.color = Color(0.02, 0.03, 0.06, 0.45)
		shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shade)

	# ---- PLAYER CHARACTER (centre-left, sitting at desk) ----
	if ResourceLoader.exists("res://assets/player_desk.png"):
		var pc := TextureRect.new()
		pc.texture = load("res://assets/player_desk.png")
		pc.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pc.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pc.position = Vector2(300, 286)
		pc.size     = Vector2(260, 230)
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(pc)

	# ---- ENEMY CHARACTER (centre-right) ----
	if ResourceLoader.exists("res://assets/enemy_monitor.png"):
		var ec := TextureRect.new()
		ec.texture = load("res://assets/enemy_monitor.png")
		ec.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ec.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ec.position = Vector2(820, 270)
		ec.size     = Vector2(290, 250)
		ec.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(ec)

	# ---- TOP BAR ----
	var top := ColorRect.new()
	top.color = Color(0.0, 0.04, 0.0, 0.55)
	top.size = Vector2(vp.x, 44)
	top.position = Vector2(0, 0)
	add_child(top)
	var top_rule := ColorRect.new()
	top_rule.color = Color(0.0, 0.7, 0.26, 0.5)
	top_rule.size = Vector2(vp.x, 1)
	top_rule.position = Vector2(0, 44)
	add_child(top_rule)

	_turn_lbl = Label.new()
	_turn_lbl.text = "TURN 1"
	_turn_lbl.add_theme_font_size_override("font_size", 15)
	_turn_lbl.add_theme_color_override("font_color", Color(0.22, 1.0, 0.42))
	_turn_lbl.position = Vector2(vp.x / 2.0 - 50, 12)
	_turn_lbl.size = Vector2(100, 22)
	_turn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_turn_lbl)

	var lvl_lbl := Label.new()
	lvl_lbl.text = "DAY %d — %s" % [_level_data.get("id", 1), _level_data.get("name", "Battle")]
	lvl_lbl.add_theme_font_size_override("font_size", 15)
	lvl_lbl.add_theme_color_override("font_color", Color(0.22, 1.0, 0.42))
	lvl_lbl.position = Vector2(12, 12)
	lvl_lbl.size = Vector2(460, 22)
	add_child(lvl_lbl)

	var retreat := Button.new()
	retreat.text = "⎋ Retreat"
	retreat.custom_minimum_size = Vector2(104, 30)
	retreat.position = Vector2(vp.x - 116, 7)
	retreat.add_theme_font_size_override("font_size", 13)
	retreat.add_theme_color_override("font_color", Color(0.22, 1.0, 0.42))
	var rt_s := StyleBoxFlat.new()
	rt_s.bg_color = Color(0.0, 0.10, 0.04, 0.85)
	rt_s.border_color = Color(0.0, 0.7, 0.26, 0.8)
	rt_s.set_border_width_all(1)
	rt_s.set_corner_radius_all(4)
	retreat.add_theme_stylebox_override("normal", rt_s)
	retreat.pressed.connect(func(): GameManager.go_to_level_select())
	add_child(retreat)

	# ---- PLAYER STATS (left panel) ----
	_build_player_panel(vp)

	# ---- ENEMY AREA (centre) ----
	_build_enemy_panel(vp, ed)

	# ---- BATTLE LOG (centre-top, also carries PROTO tips) ----
	_build_log_panel(vp)

	# ---- HAND AREA ----
	_build_hand_area(vp)

	# ---- TOOLTIP (hidden by default) ----
	_build_tooltip(vp)

func _build_player_panel(vp: Vector2) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.03, 0.07, 0.14, 0.82)
	s.border_color = Color(0.0, 0.7, 0.45, 0.9)
	s.set_border_width_all(1)
	s.border_width_left = 3
	s.set_corner_radius_all(6)

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", s)
	panel.position = Vector2(8, 52)
	panel.custom_minimum_size = Vector2(224, 0)
	add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 5)
	panel.add_child(vbox)

	_lbl(vbox, "⚡  NETWARS AGENT", 13, Color(0.0, 0.9, 0.6))
	_sep(vbox)

	_lbl(vbox, "SECURITY HEALTH", 11, Color(0.4, 0.75, 0.5))

	_hp_bar = ProgressBar.new()
	_hp_bar.min_value = 0
	_hp_bar.max_value = _player_max_hp
	_hp_bar.value = _player_hp
	_hp_bar.show_percentage = false
	_hp_bar.custom_minimum_size = Vector2(200, 16)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.0, 0.72, 0.35)
	_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	vbox.add_child(_hp_bar)

	_hp_lbl = Label.new()
	_hp_lbl.text = "%d / %d HP" % [_player_hp, _player_max_hp]
	_hp_lbl.add_theme_font_size_override("font_size", 14)
	_hp_lbl.add_theme_color_override("font_color", Color.WHITE)
	vbox.add_child(_hp_lbl)

	_sep(vbox)

	_shield_lbl = Label.new()
	_shield_lbl.text = "🛡  Shield: 0"
	_shield_lbl.add_theme_font_size_override("font_size", 13)
	_shield_lbl.add_theme_color_override("font_color", Color(0.5, 0.7, 1.0))
	vbox.add_child(_shield_lbl)

	_energy_lbl = Label.new()
	_energy_lbl.text = "⚡  Energy: 3 / 3"
	_energy_lbl.add_theme_font_size_override("font_size", 14)
	_energy_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.0))
	vbox.add_child(_energy_lbl)

	_sep(vbox)

	_deck_lbl = Label.new()
	_deck_lbl.text = "📚 Deck: %d  🗑 Disc: 0" % _deck.size()
	_deck_lbl.add_theme_font_size_override("font_size", 12)
	_deck_lbl.add_theme_color_override("font_color", Color(0.55, 0.6, 0.78))
	_deck_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vbox.add_child(_deck_lbl)

	var tips_sep := _sep(vbox)
	tips_sep.add_theme_color_override("color", Color(0.15, 0.25, 0.4))

	var tip_lbl := Label.new()
	tip_lbl.text = "Hover cards\nfor real-world tips"
	tip_lbl.add_theme_font_size_override("font_size", 11)
	tip_lbl.add_theme_color_override("font_color", Color(0.38, 0.5, 0.72))
	tip_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(tip_lbl)

func _build_enemy_panel(vp: Vector2, ed: Dictionary) -> void:
	# Compact enemy info at the TOP-RIGHT (matches target design):
	# name, red threat-level bar, HP text, and next-attack readout.
	var rx := vp.x - 296.0
	var rw := 280.0

	var name_lbl := Label.new()
	name_lbl.text = ed.get("name", "Unknown Threat")
	name_lbl.add_theme_font_size_override("font_size", 19)
	name_lbl.add_theme_color_override("font_color", Color(1.0, 0.32, 0.32))
	name_lbl.add_theme_color_override("font_outline_color", Color(0.12, 0.0, 0.0))
	name_lbl.add_theme_constant_override("outline_size", 3)
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	name_lbl.position = Vector2(rx, 60)
	name_lbl.size = Vector2(rw, 26)
	add_child(name_lbl)

	_ehp_bar = ProgressBar.new()
	_ehp_bar.min_value = 0
	_ehp_bar.max_value = _enemy_max_hp
	_ehp_bar.value = _enemy_hp
	_ehp_bar.show_percentage = false
	_ehp_bar.position = Vector2(rx, 90)
	_ehp_bar.size = Vector2(rw, 16)
	_ehp_bar.custom_minimum_size = Vector2(rw, 16)
	var ehp_bg := StyleBoxFlat.new()
	ehp_bg.bg_color = Color(0.12, 0.02, 0.02, 0.9)
	ehp_bg.set_corner_radius_all(3)
	_ehp_bar.add_theme_stylebox_override("background", ehp_bg)
	var ehp_fill := StyleBoxFlat.new()
	ehp_fill.bg_color = Color(0.86, 0.13, 0.13)
	ehp_fill.set_corner_radius_all(3)
	_ehp_bar.add_theme_stylebox_override("fill", ehp_fill)
	add_child(_ehp_bar)

	_ehp_lbl = Label.new()
	_ehp_lbl.text = "%d / %d HP" % [_enemy_hp, _enemy_max_hp]
	_ehp_lbl.add_theme_font_size_override("font_size", 14)
	_ehp_lbl.add_theme_color_override("font_color", Color(0.92, 0.92, 0.92))
	_ehp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_ehp_lbl.position = Vector2(rx, 110)
	_ehp_lbl.size = Vector2(rw, 20)
	add_child(_ehp_lbl)

	_eatk_lbl = Label.new()
	_eatk_lbl.text = "Next attack: loading..."
	_eatk_lbl.add_theme_font_size_override("font_size", 12)
	_eatk_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.0))
	_eatk_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_eatk_lbl.position = Vector2(rx, 132)
	_eatk_lbl.size = Vector2(rw, 18)
	add_child(_eatk_lbl)

func _build_log_panel(vp: Vector2) -> void:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.0, 0.05, 0.025, 0.78)
	s.border_color = Color(0.0, 0.7, 0.28, 0.85)
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left = 10
	s.content_margin_right = 10
	s.content_margin_top = 6
	s.content_margin_bottom = 6

	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", s)
	panel.position = Vector2(vp.x / 2.0 - 175, 56)
	panel.size = Vector2(310, 205)
	add_child(panel)

	var vbox := VBoxContainer.new()
	panel.add_child(vbox)

	_lbl(vbox, "  📋  BATTLE LOG", 12, Color(0.22, 1.0, 0.42))
	_sep(vbox)

	_log_rtl = RichTextLabel.new()
	_log_rtl.bbcode_enabled = true
	_log_rtl.add_theme_font_size_override("normal_font_size", 11)
	_log_rtl.add_theme_color_override("default_color", Color(0.78, 0.84, 0.92))
	_log_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_rtl.custom_minimum_size = Vector2(290, 165)
	_log_rtl.scroll_following = true
	vbox.add_child(_log_rtl)

func _build_hand_area(vp: Vector2) -> void:
	var bar_h := 214.0
	var hand_bg := ColorRect.new()
	hand_bg.color = Color(0.012, 0.03, 0.016, 0.92)
	hand_bg.position = Vector2(0, vp.y - bar_h)
	hand_bg.size = Vector2(vp.x, bar_h)
	add_child(hand_bg)

	var hand_border := ColorRect.new()
	hand_border.color = Color(0.0, 0.6, 0.24, 0.7)
	hand_border.position = Vector2(0, vp.y - bar_h)
	hand_border.size = Vector2(vp.x, 2)
	add_child(hand_border)

	# End turn button — flush to the right edge, fills the bar height
	var end_w := 150.0
	_end_btn = Button.new()
	_end_btn.text = "END\nTURN"
	_end_btn.position = Vector2(vp.x - end_w - 14, vp.y - bar_h + 28)
	_end_btn.custom_minimum_size = Vector2(end_w, bar_h - 56)
	_end_btn.size = Vector2(end_w, bar_h - 56)
	_end_btn.add_theme_font_size_override("font_size", 22)
	_end_btn.add_theme_color_override("font_color", Color.WHITE)
	var end_s := StyleBoxFlat.new()
	end_s.bg_color = Color(0.55, 0.08, 0.08)
	end_s.border_color = Color(1.0, 0.3, 0.3)
	end_s.set_border_width_all(2)
	end_s.set_corner_radius_all(8)
	var end_h := end_s.duplicate() as StyleBoxFlat
	end_h.bg_color = Color(0.72, 0.12, 0.12)
	_end_btn.add_theme_stylebox_override("normal", end_s)
	_end_btn.add_theme_stylebox_override("hover", end_h)
	_end_btn.pressed.connect(_on_end_turn)
	add_child(_end_btn)

	# Card row — spread across the width left of the END TURN button
	var row_left := 16.0
	var row_right := vp.x - end_w - 36.0
	_hand_box = HBoxContainer.new()
	_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER
	# Wide separation so a full hand of 5 cards spreads to fill the bar
	_hand_box.add_theme_constant_override("separation", 26)
	_hand_box.position = Vector2(row_left, vp.y - bar_h + 8)
	_hand_box.size = Vector2(row_right - row_left, bar_h - 16)
	add_child(_hand_box)

func _build_tooltip(vp: Vector2) -> void:
	var ts := StyleBoxFlat.new()
	ts.bg_color = Color(0.09, 0.14, 0.26, 0.96)
	ts.border_color = Color(0.0, 0.72, 1.0)
	ts.set_border_width_all(2)
	ts.set_corner_radius_all(10)
	ts.content_margin_left = 12
	ts.content_margin_right = 12
	ts.content_margin_top = 10
	ts.content_margin_bottom = 10

	_tip_panel = PanelContainer.new()
	_tip_panel.add_theme_stylebox_override("panel", ts)
	_tip_panel.visible = false
	_tip_panel.z_index = 100
	_tip_panel.position = Vector2(10, 10)
	_tip_panel.size = Vector2(360, 180)
	add_child(_tip_panel)

	_tip_rtl = RichTextLabel.new()
	_tip_rtl.bbcode_enabled = true
	_tip_rtl.add_theme_font_size_override("normal_font_size", 12)
	_tip_rtl.fit_content = false
	_tip_rtl.scroll_active = false
	_tip_rtl.size = Vector2(338, 160)
	_tip_panel.add_child(_tip_rtl)

# ------------------------------------------------------------------ #
#  Helpers
# ------------------------------------------------------------------ #
func _lbl(parent: Node, txt: String, sz: int, col: Color) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", sz)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _sep(parent: Node) -> HSeparator:
	var s := HSeparator.new()
	parent.add_child(s)
	return s

# ================================================================== #
#  GAME LOGIC
# ================================================================== #
func _start_player_turn() -> void:
	_is_enemy_turn = false
	_player_shield = 0
	_player_energy = 3
	_draw_cards(5)
	_update_ui()
	_update_enemy_intent()

	if _turn == 1:
		var intro: String = (_level_data.get("enemy", {}) as Dictionary).get("proto_intro",
			"Time to fight! Play the right defence cards to defeat this threat!")
		_proto(intro)
	else:
		_proto("Your turn! You have [color=#ffee00][b]%d energy[/b][/color]. Pick the best defence against this [b]%s[/b]!" % [
			_player_energy, _threat_type.replace("_", " ")])

	_log("[color=#3bff6e]—— YOUR TURN — Turn %d ——[/color]" % _turn)
	_end_btn.disabled = false

func _draw_cards(n: int) -> void:
	for _i in range(n):
		if _hand.size() >= MAX_HAND:
			break
		if _deck.is_empty():
			if _discard.is_empty():
				break
			_deck = _discard.duplicate()
			_discard.clear()
			_deck.shuffle()
			_log("[color=#9999ff]📚 Deck reshuffled from discard pile.[/color]")
		if not _deck.is_empty():
			_hand.append(_deck.pop_back())
	_refresh_hand()

func _refresh_hand() -> void:
	for c in _hand_box.get_children():
		c.queue_free()
	for cd in _hand:
		_hand_box.add_child(_make_card_node(cd))

func _make_card_node(cd: Dictionary) -> Control:
	var ctype:  String = cd.get("type", "counter")
	var is_trap: bool  = cd.get("is_trap", false)
	var cost:   int    = cd.get("energy_cost", 1)
	var col:    Color  = _type_col(ctype)
	var can_play: bool = (cost <= _player_energy) and not _is_enemy_turn

	# Outer panel
	var s := StyleBoxFlat.new()
	s.bg_color = Color(col.r * 0.18, col.g * 0.18, col.b * 0.18, 1.0)
	s.border_color = col if can_play else col.darkened(0.4)
	s.set_border_width_all(2)
	s.set_corner_radius_all(8)

	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(132, 196)
	card.add_theme_stylebox_override("panel", s)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 2)
	card.add_child(vbox)

	# Energy cost (top right)
	var cost_row := HBoxContainer.new()
	vbox.add_child(cost_row)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cost_row.add_child(spacer)
	var cost_lbl := Label.new()
	cost_lbl.text = "⚡%d" % cost
	cost_lbl.add_theme_font_size_override("font_size", 12)
	cost_lbl.add_theme_color_override("font_color", Color(1.0, 0.9, 0.0) if can_play else Color(0.5, 0.5, 0.3))
	cost_row.add_child(cost_lbl)

	# Type colour bar
	var bar := ColorRect.new()
	bar.color = col if can_play else col.darkened(0.4)
	bar.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(bar)

	# Card name
	var name_lbl := Label.new()
	name_lbl.text = cd.get("name", "Card")
	name_lbl.add_theme_font_size_override("font_size", 12)
	name_lbl.add_theme_color_override("font_color",
		Color.WHITE if can_play else Color(0.5, 0.5, 0.5))
	name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.custom_minimum_size = Vector2(0, 38)
	vbox.add_child(name_lbl)

	vbox.add_child(_sep_line())

	# Description
	var desc_lbl := Label.new()
	desc_lbl.text = cd.get("description", "")
	desc_lbl.add_theme_font_size_override("font_size", 10)
	desc_lbl.add_theme_color_override("font_color",
		Color(0.8, 0.85, 0.9) if can_play else Color(0.4, 0.4, 0.45))
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size = Vector2(0, 62)
	vbox.add_child(desc_lbl)

	# Stats row
	var eff: Dictionary = cd.get("effectiveness", {})
	var fx:  Dictionary = cd.get("effects", {})
	var vs: int = int(eff.get(_threat_type, int(fx.get("damage", 0))))
	var stat_lbl := Label.new()
	if is_trap:
		stat_lbl.text = "⚠️ RISKY HABIT"
		stat_lbl.add_theme_color_override("font_color", Color(1.0, 0.35, 0.35))
	else:
		var parts: Array = []
		if vs > 0:
			parts.append("⚔ %d" % vs)
		elif vs < 0:
			parts.append("💔 %d" % abs(vs))
		if fx.get("shield", 0) > 0: parts.append("🛡 %d" % fx.get("shield", 0))
		if fx.get("heal",   0) > 0: parts.append("❤ %d" % fx.get("heal",   0))
		if fx.get("draw",   0) > 0: parts.append("📚+%d" % fx.get("draw",  0))
		stat_lbl.text = " ".join(parts) if parts else "—"
		stat_lbl.add_theme_color_override("font_color",
			Color(0.95, 0.95, 0.65) if can_play else Color(0.4, 0.4, 0.4))
	stat_lbl.add_theme_font_size_override("font_size", 11)
	stat_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(stat_lbl)

	# Type tag
	var type_lbl := Label.new()
	type_lbl.text = "[%s]" % ctype.capitalize()
	type_lbl.add_theme_font_size_override("font_size", 10)
	type_lbl.add_theme_color_override("font_color",
		col if can_play else col.darkened(0.4))
	type_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(type_lbl)

	# Dim overlay when can't afford
	if not can_play:
		var dim := ColorRect.new()
		dim.color = Color(0, 0, 0, 0.48)
		dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card.add_child(dim)

	# Hover events
	card.mouse_entered.connect(func():
		_show_tip(cd, card.global_position)
		if can_play:
			var hs := s.duplicate() as StyleBoxFlat
			hs.bg_color = hs.bg_color.lightened(0.18)
			hs.border_width_top = 3; hs.border_width_bottom = 3
			hs.border_width_left = 3; hs.border_width_right = 3
			card.add_theme_stylebox_override("panel", hs)
	)
	card.mouse_exited.connect(func():
		_hide_tip()
		card.add_theme_stylebox_override("panel", s)
	)

	# Click to play
	card.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton \
		and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT \
		and (ev as InputEventMouseButton).pressed:
			if can_play and not _is_enemy_turn and not _battle_over:
				_play_card(cd, card)
	)
	return card

func _sep_line() -> HSeparator:
	var s := HSeparator.new()
	s.add_theme_color_override("color", Color(0.25, 0.35, 0.55))
	return s

func _type_col(t: String) -> Color:
	match t:
		"counter":    return Color(0.9, 0.22, 0.22)
		"prevention": return Color(0.18, 0.52, 0.92)
		"detection":  return Color(0.92, 0.82, 0.12)
		"recovery":   return Color(0.12, 0.82, 0.35)
		"trap":       return Color(0.62, 0.1, 0.72)
		_:            return Color(0.5, 0.5, 0.5)

# ================================================================== #
#  CARD PLAY
# ================================================================== #
func _play_card(cd: Dictionary, node: Control) -> void:
	if cd not in _hand:
		return  # Guard against double-play

	var cost:    int        = cd.get("energy_cost", 1)
	var is_trap: bool       = cd.get("is_trap", false)
	var eff:     Dictionary = cd.get("effectiveness", {})
	var fx:      Dictionary = cd.get("effects", {})
	var proto:   Dictionary = cd.get("proto_comment", {})
	var tip:     String     = cd.get("tooltip", "")
	var cname:   String     = cd.get("name", "Card")

	_player_energy -= cost
	_hand.erase(cd)
	_discard.append(cd)
	node.queue_free()

	if is_trap:
		# Bad habit card — hurts the player
		var dmg: int  = absi(fx.get("damage", 10))
		var bleed: int = absi(fx.get("heal", 0))
		_apply_player_damage(dmg + bleed)
		_log("[color=#ff4040]⚠ TRAP! '%s' backfired — -%d HP![/color]" % [cname, dmg + bleed])
		_proto("[b][color=#ff4040]⚠ TRAP CARD PLAYED![/color][/b]  " + proto.get("trap",
			"That's a risky habit!") + "\n\n[color=#ffcc44]💡 Real tip: [/color][color=#b8d0ff]" + tip + "[/color]")
	else:
		# Effective card — damage based on how relevant it is to this threat
		var threat_dmg: int = eff.get(_threat_type, fx.get("damage", 5))
		var is_effective: bool = threat_dmg >= 15
		var actual_dmg: int = max(0, threat_dmg - _enemy_def)

		if threat_dmg > 0:
			_enemy_hp = max(0, _enemy_hp - actual_dmg)
			_log("[color=#00ee88]⚔ '%s' → [b]%d damage[/b]! (Threat: %d/%d)[/color]" % [
				cname, actual_dmg, _enemy_hp, _enemy_max_hp])
		elif threat_dmg <= 0:
			_log("[color=#aaaaaa]⚡ '%s' played — minimal effect against this threat.[/color]" % cname)

		# Shield
		var shld: int = fx.get("shield", 0)
		if shld > 0:
			_player_shield += shld
			_log("[color=#5599ff]🛡  Gained %d shield points![/color]" % shld)

		# Heal
		var heal: int = fx.get("heal", 0)
		if heal > 0:
			_player_hp = min(_player_max_hp, _player_hp + heal)
			_log("[color=#44ee88]❤  Restored %d HP![/color]" % heal)

		# Draw bonus
		var draw_n: int = fx.get("draw", 0)
		if draw_n > 0:
			_draw_cards(draw_n)
			_log("[color=#aaaaff]📚  Drew %d extra cards![/color]" % draw_n)

		if is_effective:
			_correct_plays += 1
			_proto("[b][color=#00ff88]✅ EXCELLENT CHOICE![/color][/b]  " +
				proto.get("effective", "Great defence!") +
				"\n\n[color=#ffcc44]💡 Real-world tip: [/color][color=#b8d0ff]" + tip + "[/color]")
		else:
			_proto("[b][color=#ffbb33]⚡ Card played.[/color][/b]  " +
				proto.get("neutral", "That helped a little — but there may be a stronger defence for this specific threat type.") +
				"\n\n[color=#ffcc44]💡 Tip: [/color][color=#b8d0ff]" + tip + "[/color]")

	_update_ui()

	if _enemy_hp <= 0:
		_victory()

# ================================================================== #
#  TURNS
# ================================================================== #
func _on_end_turn() -> void:
	if _is_enemy_turn or _battle_over:
		return
	_end_btn.disabled = true
	_hide_tip()

	# Discard remaining hand
	for cd in _hand:
		_discard.append(cd)
	_hand.clear()
	_refresh_hand()

	_enemy_turn()

func _enemy_turn() -> void:
	_is_enemy_turn = true
	_turn += 1
	_turn_lbl.text = "Turn %d" % _turn
	_log("[color=#ff6666]══════ ENEMY TURN ══════[/color]")

	var ed:      Dictionary = _level_data.get("enemy", {})
	var attacks: Dictionary = ed.get("attacks", {})
	var atk_key: String     = _atk_pattern[_atk_idx % _atk_pattern.size()]
	_atk_idx += 1

	var atk_info: Dictionary = attacks.get(atk_key,
		{"damage": _enemy_atk, "message": "The threat launches an attack!", "proto": ""})
	var atk_msg: String = str(atk_info.get("message", "Attack!"))
	var atk_dmg: int = int(atk_info.get("damage", _enemy_atk))
	var atk_proto: String = str(atk_info.get("proto", ""))
	var effect: String = str(atk_info.get("effect", ""))

	_log("[color=#ffaaaa]%s[/color]" % atk_msg)

	match effect:
		"confused":
			_log("[color=#ff88ff]You feel disoriented — panic is the attacker's weapon! Stay calm.[/color]")
		"drain_energy":
			_log("[color=#ffff66]The attack saps your resources![/color]")
		"drain_card":
			if not _discard.is_empty():
				_discard.pop_back()
			_log("[color=#cc88ff]A countermeasure was disrupted![/color]")

	_proto("[b][color=#ff4444]⚠ ENEMY ATTACKS![/color][/b]  " + atk_msg +
		("\n\n" + atk_proto if not atk_proto.is_empty() else ""))

	_apply_player_damage(atk_dmg)
	_log("[color=#ff6666]You take [b]%d damage[/b].[/color]" % atk_dmg)
	_update_ui()

	if _player_hp <= 0:
		_defeat()
		return

	await get_tree().create_timer(0.9).timeout
	if not _battle_over:
		_start_player_turn()

func _apply_player_damage(dmg: int) -> void:
	if _player_shield > 0:
		var blocked := mini(_player_shield, dmg)
		_player_shield -= blocked
		dmg -= blocked
		if blocked > 0:
			_log("[color=#5599ff]🛡  Shield absorbed %d damage![/color]" % blocked)
	_player_hp = max(0, _player_hp - dmg)

func _update_enemy_intent() -> void:
	var attacks: Dictionary = (_level_data.get("enemy", {}) as Dictionary).get("attacks", {})
	var next_key: String = _atk_pattern[_atk_idx % _atk_pattern.size()]
	var next_atk: Dictionary = attacks.get(next_key, {})
	_eatk_lbl.text = "Next attack: ~%d dmg" % next_atk.get("damage", _enemy_atk)

# ================================================================== #
#  UI UPDATE
# ================================================================== #
func _update_ui() -> void:
	_hp_bar.value     = _player_hp
	_hp_lbl.text      = "%d / %d HP" % [_player_hp, _player_max_hp]
	_shield_lbl.text  = "🛡  Shield: %d" % _player_shield
	_energy_lbl.text  = "⚡  Energy: %d / 3" % _player_energy
	_deck_lbl.text    = "📚 Deck: %d  🗑 Disc: %d" % [_deck.size(), _discard.size()]
	_ehp_bar.value    = _enemy_hp
	_ehp_lbl.text     = "%d / %d" % [_enemy_hp, _enemy_max_hp]
	# Colour HP bar red when low
	if _player_hp <= _player_max_hp * 0.3:
		var red_fill := StyleBoxFlat.new()
		red_fill.bg_color = Color(0.8, 0.15, 0.15)
		_hp_bar.add_theme_stylebox_override("fill", red_fill)

func _proto(msg: String) -> void:
	# PROTO tips now appear inline in the battle log (no separate panel).
	_log("[color=#3bff6e]🤖 PROTO:[/color] [color=#bfe9c2]%s[/color]" % msg)

func _log(msg: String) -> void:
	_log_rtl.append_text(msg + "\n")

# ================================================================== #
#  TOOLTIP
# ================================================================== #
func _show_tip(cd: Dictionary, card_pos: Vector2) -> void:
	var eff: Dictionary = cd.get("effectiveness", {})
	var vs: int = eff.get(_threat_type, cd.get("effects", {}).get("damage", 0))

	var t := "[b][color=#00ccff]%s[/color][/b]\n" % cd.get("name", "")
	t += "[color=#8899cc]Type: %s  |  Cost: ⚡%d[/color]\n" % [
		cd.get("type", "").capitalize(), cd.get("energy_cost", 1)]
	t += "[color=#cccccc]%s[/color]\n\n" % cd.get("description", "")

	if cd.get("is_trap", false):
		t += "[color=#ff4444]⚠️  WARNING: This card represents a BAD habit and will hurt you![/color]\n\n"

	var tip: String = cd.get("tooltip", "")
	if not tip.is_empty():
		t += "[color=#ffcc44]💡 Real-world tip:[/color]\n[color=#aac8ff]%s[/color]\n\n" % tip

	var eff_text := ""
	if vs > 0:
		var rating := "Weak" if vs < 10 else ("Good" if vs < 18 else "EXCELLENT ★")
		eff_text = "[color=#00ff88]vs %s: %s  (%d dmg)[/color]" % [
			_threat_type.replace("_", " ").capitalize(), rating, vs]
	elif vs < 0:
		eff_text = "[color=#ff4444]vs %s: BACKFIRES  (%d dmg to you)[/color]" % [
			_threat_type.replace("_", " ").capitalize(), abs(vs)]
	if not eff_text.is_empty():
		t += eff_text

	_tip_rtl.text = t

	var vp: Vector2 = Vector2(get_viewport_rect().size)
	var tx: float = clampf(card_pos.x - 180.0, 5.0, vp.x - 370.0)
	var ty: float = clampf(card_pos.y - 190.0, 48.0, vp.y - 420.0)
	_tip_panel.position = Vector2(tx, ty)
	_tip_panel.visible = true

func _hide_tip() -> void:
	_tip_panel.visible = false

# ================================================================== #
#  WIN / LOSE
# ================================================================== #
func _victory() -> void:
	if _battle_over:
		return
	_battle_over = true
	_end_btn.disabled = true
	_log("[color=#00ff88][b]🎉  THREAT NEUTRALISED!  VICTORY![/b][/color]")
	_proto("[b][color=#00ff88]Outstanding work, Agent![/color][/b]  " +
		"You defeated the [b]%s[/b]! " % (_level_data.get("enemy", {}) as Dictionary).get("name", "threat") +
		(_level_data.get("victory_message", "") as String).split(".")[0] + ".")

	# Flash green
	var flash := ColorRect.new()
	flash.color = Color(0.0, 1.0, 0.3, 0.0)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.z_index = 50
	add_child(flash)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.35, 0.3)
	tw.tween_property(flash, "color:a", 0.0,  0.4)

	await get_tree().create_timer(2.0).timeout
	GameManager.complete_level(_level_data.get("id", 1), _player_hp, _correct_plays)

func _defeat() -> void:
	if _battle_over:
		return
	_battle_over = true
	_end_btn.disabled = true
	_log("[color=#ff4444][b]💔  SECURITY BREACHED!  DEFEAT![/b][/color]")
	_proto("[b][color=#ff4444]Security compromised![/color][/b]  Don't give up — " +
		(_level_data.get("defeat_message", "") as String).split(".")[0] + ". Review your defences and try again!")

	# Flash red
	var flash := ColorRect.new()
	flash.color = Color(1.0, 0.0, 0.0, 0.0)
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	flash.z_index = 50
	add_child(flash)
	var tw := create_tween()
	tw.tween_property(flash, "color:a", 0.35, 0.3)
	tw.tween_property(flash, "color:a", 0.0,  0.5)

	await get_tree().create_timer(2.2).timeout
	GameManager.player_data["current_level"] = _level_data.get("id", 1)
	GameManager.trigger_game_over()

# ================================================================-- #
func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed:
		var kc := (event as InputEventKey).keycode
		if (kc == KEY_SPACE or kc == KEY_ENTER) and not _is_enemy_turn and not _battle_over:
			_on_end_turn()
