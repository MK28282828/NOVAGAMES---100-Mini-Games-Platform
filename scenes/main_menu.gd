extends Control
# NOVAGAMES ana menü. Arayüz kodla kurulur (sahne dosyası bakımı kolay olsun diye).

const C_BG := Color("0b0f1e")
const C_BG2 := Color("141a38")
const C_CARD := Color("1c2347")
const C_ACCENT := Color("7c5cff")
const C_GOLD := Color("ffc83d")
const C_TEXT := Color("ffffff")
const C_MUTED := Color("9aa3c7")
const CAT_COLORS := {
	"arcade": Color("e0446f"), "puzzle": Color("22a99b"), "reflex": Color("d98a1f"),
	"strategy": Color("3f7de0"), "casual": Color("8a52e0"),
}

var _ui: Control
var _tab := "home"
var _category := "all"

func _ready() -> void:
	_ui = Control.new()
	add_child(_ui)
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Loc.language_changed.connect(_rebuild)
	GameState.changed.connect(_rebuild)
	GameState.achievement_unlocked.connect(_on_achievement)
	_rebuild()

# ---------- Yardımcılar ----------
func _panel(color: Color, radius := 28) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(20)
	return s

func _card(color := C_CARD) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel(color))
	return p

func _label(text: String, size := 28, color := C_TEXT, wrap := true) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l

func _style_button(b: Button, color: Color, font_size := 28, radius := 24) -> void:
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = color
		if state == "pressed":
			sb.bg_color = color.lightened(0.2)
		elif state == "disabled":
			sb.bg_color = color.darkened(0.25)
		sb.set_corner_radius_all(radius)
		sb.set_content_margin_all(16)
		b.add_theme_stylebox_override(state, sb)
	b.add_theme_font_size_override("font_size", font_size)

func _show_toast(msg: String) -> void:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _panel(Color(0, 0, 0, 0.85), 24))
	p.add_child(_label(msg, 26))
	add_child(p)
	p.anchor_left = 0.05
	p.anchor_right = 0.95
	p.anchor_top = 0.88
	p.anchor_bottom = 0.88
	p.offset_left = 0
	p.offset_right = 0
	p.offset_top = 0
	p.offset_bottom = 0
	p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	get_tree().create_timer(2.2).timeout.connect(p.queue_free)

func _on_achievement(id: String) -> void:
	_show_toast(Loc.t("ach_unlocked") + ": " + Loc.t(id))

func _set_tab(t: String) -> void:
	_tab = t
	_rebuild()

func _set_category(c: String) -> void:
	_category = c
	_rebuild()

# ---------- Ana yapı ----------
func _rebuild() -> void:
	for c in _ui.get_children():
		c.queue_free()
	var bg := ColorRect.new()
	bg.color = C_BG
	_ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 0)
	_ui.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	root.add_child(_top_bar())

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)

	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	scroll.add_child(margin)

	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 20)
	margin.add_child(body)

	match _tab:
		"home": _build_home(body)
		"quests": _build_quests(body)
		"achievements": _build_achievements(body)
		"profile": _build_profile(body)

	root.add_child(_bottom_nav())

func _top_bar() -> Control:
	var p := PanelContainer.new()
	var s := _panel(C_BG2, 0)
	s.content_margin_top = 60 if (OS.has_feature("mobile") or OS.has_feature("web")) else 20
	p.add_theme_stylebox_override("panel", s)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 20)
	p.add_child(h)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(_label(GameState.player_name, 32, C_TEXT, false))
	v.add_child(_label("%s %d" % [Loc.t("level"), GameState.level()], 24, C_MUTED, false))
	h.add_child(v)
	h.add_child(_label("%s: %d" % [Loc.t("gold"), GameState.gold], 28, C_GOLD, false))
	h.add_child(_label("%s: %d" % [Loc.t("points"), GameState.points], 28, C_TEXT, false))
	return p

func _bottom_nav() -> Control:
	var p := PanelContainer.new()
	var s := _panel(C_BG2, 0)
	s.content_margin_bottom = 40 if (OS.has_feature("mobile") or OS.has_feature("web")) else 16
	p.add_theme_stylebox_override("panel", s)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	p.add_child(h)
	for t in ["home", "quests", "achievements", "profile"]:
		var b := Button.new()
		b.text = Loc.t(t)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(b, C_ACCENT if t == _tab else C_CARD, 24, 20)
		b.pressed.connect(_set_tab.bind(t))
		h.add_child(b)
	return p

# ---------- Sekmeler ----------
func _build_home(body: VBoxContainer) -> void:
	var hero := _card(C_ACCENT)
	var hv := VBoxContainer.new()
	hero.add_child(hv)
	hv.add_child(_label(Loc.t("app_title"), 56))
	hv.add_child(_label(Loc.t("app_subtitle"), 26, Color("e6e0ff")))
	hv.add_child(_label("%s: %d / %d" % [Loc.t("playable"), GameRegistry.playable_count(), GameRegistry.games.size()], 26, C_GOLD))
	body.add_child(hero)

	var chips := HFlowContainer.new()
	chips.add_theme_constant_override("h_separation", 12)
	chips.add_theme_constant_override("v_separation", 12)
	body.add_child(chips)
	for cat in ["all"] + GameRegistry.CATEGORIES:
		var b := Button.new()
		b.text = Loc.t("all") if cat == "all" else Loc.t("cat_" + cat)
		_style_button(b, C_ACCENT if cat == _category else C_CARD, 26, 30)
		b.pressed.connect(_set_category.bind(cat))
		chips.add_child(b)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	body.add_child(grid)
	for g in GameRegistry.get_games(_category):
		grid.add_child(_game_card(g))

func _game_card(g: Dictionary) -> Button:
	var b := Button.new()
	var state := GameRegistry.state_of(g)
	var cat: String = g.get("category", "casual")
	var sub := Loc.t("cat_" + cat)
	if state == "dev":
		sub = Loc.t("in_dev")
	elif state == "locked":
		sub = Loc.t("coming_soon")
	b.text = "#%02d\n%s\n%s" % [int(g["number"]), GameRegistry.name_of(g), sub]
	b.custom_minimum_size = Vector2(0, 230)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var color: Color = C_CARD
	if state == "playable":
		color = CAT_COLORS[cat]
	elif state == "dev":
		color = CAT_COLORS[cat].darkened(0.45)
	_style_button(b, color, 28, 32)
	if state == "locked":
		b.add_theme_color_override("font_color", C_MUTED)
	b.pressed.connect(_open_game.bind(g))
	return b

func _open_game(g: Dictionary) -> void:
	var state := GameRegistry.state_of(g)
	if state == "playable":
		get_tree().change_scene_to_file(g["scene"])
	elif state == "dev":
		_show_toast(Loc.t("game_not_ready"))
	else:
		_show_toast(Loc.t("coming_soon"))

func _build_quests(body: VBoxContainer) -> void:
	body.add_child(_label(Loc.t("quests"), 44))
	for q in GameState.get_quests():
		var card := _card()
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 12)
		card.add_child(v)
		v.add_child(_label(Loc.t(q["id"]), 30))
		var bar := ProgressBar.new()
		bar.max_value = q["target"]
		bar.value = minf(float(q["progress"]), float(q["target"]))
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 24)
		v.add_child(bar)
		var row := HBoxContainer.new()
		v.add_child(row)
		row.add_child(_label("%d / %d" % [mini(q["progress"], q["target"]), q["target"]], 24, C_MUTED, false))
		var btn := Button.new()
		if q["claimed"]:
			btn.text = Loc.t("claimed")
			btn.disabled = true
			_style_button(btn, C_CARD.lightened(0.1), 24, 20)
		elif q["progress"] >= q["target"]:
			btn.text = "%s +%d" % [Loc.t("claim"), q["gold"]]
			_style_button(btn, C_ACCENT, 24, 20)
			btn.pressed.connect(GameState.claim_quest.bind(q["id"]))
		else:
			btn.text = "+%d %s" % [q["gold"], Loc.t("gold")]
			btn.disabled = true
			_style_button(btn, C_CARD.lightened(0.1), 24, 20)
		row.add_child(btn)
		body.add_child(card)

func _build_achievements(body: VBoxContainer) -> void:
	body.add_child(_label(Loc.t("achievements"), 44))
	for d in GameState.ACH_DEFS:
		var done: bool = GameState.achievements.has(d["id"])
		var card := _card(C_ACCENT.darkened(0.3) if done else C_CARD)
		var h := HBoxContainer.new()
		card.add_child(h)
		h.add_child(_label(Loc.t(d["id"]), 28))
		h.add_child(_label(Loc.t("unlocked") if done else "%d / %d" % [mini(GameState.stat_value(d["stat"]), d["target"]), d["target"]], 24, C_GOLD if done else C_MUTED, false))
		body.add_child(card)

	body.add_child(_label(Loc.t("records"), 44))
	if GameState.records.is_empty():
		body.add_child(_label(Loc.t("no_records"), 26, C_MUTED))
	for id in GameState.records:
		var g := GameRegistry.find(id)
		var gname: String = GameRegistry.name_of(g) if not g.is_empty() else id
		var card := _card()
		var h := HBoxContainer.new()
		card.add_child(h)
		h.add_child(_label(gname, 28))
		h.add_child(_label(str(GameState.records[id]), 28, C_GOLD, false))
		body.add_child(card)

func _build_profile(body: VBoxContainer) -> void:
	body.add_child(_label(Loc.t("profile"), 44))
	var card := _card()
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	card.add_child(v)
	v.add_child(_label(Loc.t("player_name"), 24, C_MUTED))
	var edit := LineEdit.new()
	edit.text = GameState.player_name
	edit.max_length = 16
	edit.add_theme_font_size_override("font_size", 30)
	edit.text_submitted.connect(GameState.set_player_name)
	v.add_child(edit)
	v.add_child(_label("%s %d" % [Loc.t("level"), GameState.level()], 30))
	var bar := ProgressBar.new()
	bar.max_value = GameState.POINTS_PER_LEVEL
	bar.value = GameState.level_progress()
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 24)
	v.add_child(bar)
	v.add_child(_label("%s: %d" % [Loc.t("points"), GameState.points], 28))
	v.add_child(_label("%s: %d" % [Loc.t("gold"), GameState.gold], 28, C_GOLD))
	v.add_child(_label("%s: %d" % [Loc.t("total_plays"), GameState.total_plays], 28))
	body.add_child(card)

	var lang_card := _card()
	var lv := VBoxContainer.new()
	lang_card.add_child(lv)
	lv.add_child(_label(Loc.t("language"), 28))
	var lh := HBoxContainer.new()
	lh.add_theme_constant_override("separation", 12)
	lv.add_child(lh)
	for l in [["tr", "Türkçe"], ["en", "English"]]:
		var b := Button.new()
		b.text = l[1]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(b, C_ACCENT if Loc.lang == l[0] else C_BG2, 28, 20)
		b.pressed.connect(GameState.set_language.bind(l[0]))
		lh.add_child(b)
	body.add_child(lang_card)

	var test_card := _card()
	var tv := VBoxContainer.new()
	test_card.add_child(tv)
	var tb := Button.new()
	tb.text = Loc.t("test_btn")
	_style_button(tb, C_BG2, 26, 20)
	tb.pressed.connect(GameState.report_game_result.bind("debug_test", 120))
	tv.add_child(tb)
	tv.add_child(_label(Loc.t("test_note"), 22, C_MUTED))
	body.add_child(test_card)
