extends Node2D

const Player = preload("res://scripts/player.gd")
const Backdrop = preload("res://scripts/backdrop.gd")
const Campaign = preload("res://scripts/campaign.gd")
const Levels = preload("res://scripts/levels.gd")
const Options = preload("res://scripts/options.gd")
const Course = preload("res://scripts/course.gd")
const LEVEL_NAMES = Levels.NAMES
const THEMES = Levels.THEMES
var mode := "menu"
var level_index := 0
var trail_index := -1
var trail_sections: Array = []
var section_scores: Array[Vector3i] = []
var section_start_score := Vector3i.ZERO
var section_banner_time := 0.0
var unlocked := 0
var completed := false
var coins := 0
var total_coins := 0
var total_gems := 0
const COINS_PER_LIFE := 50
const GEMS_PER_LIFE := 5
const MAX_LIVES := 9
const LEGACY_CHAPTER_SIZE := 25
const CHALLENGE_COUNT := 8
var coins_spent := 0
var gems_spent := 0
var lives := 3
var banked_trails := {}
var power_items: Array[Dictionary] = []
var shots: Array[Dictionary] = []
var powered_up := false
var blaster := false
var red_time := 0.0
var shot_cooldown := 0.0
var gems_collected := 0
var enemies_defeated := 0
var best_gems := {}
var best_defeats := {}
var course
var flight
var dive
var city
var journey
var expedition
var practice_unlocked := {}
var expedition_times := {}
var assisted_times := {}
var challenge_awards := {}
var options := Options.new()
var run_assists := 0
var run_damaged := false
var challenge_page := -1
var controls_label: Label
const ExpeditionRoute = preload("res://scripts/expedition/route.gd")
const Journey = preload("res://scripts/journey.gd")
const City = preload("res://scripts/city.gd")
const Dive = preload("res://scripts/dive.gd")
const Flight = preload("res://scripts/flight.gd")
var level_width := 4800.0
var celebration_time := 0.0
var hearts := 3
var elapsed := 0.0
var camera_x := 0.0
var world: Node2D
var player: CharacterBody2D
var camera: Camera2D
var hud: Control
var overlay: Control
var hud_label: Label
var hint_label: Label
var music: AudioStreamPlayer
var music_volume := 0.55
var effects_volume := 0.8
var checkpoint := Vector2(140, 520)
var checkpoint_active := false
var enemies: Array[Dictionary] = []
var pickups: Array[Dictionary] = []
var hazards: Array[Rect2] = []
var movers: Array[Dictionary] = []
var particles: Array[Dictionary] = []
var texture_cache := {}
var clock := 0.0
var goal_x := 4540.0
var checkpoint_sprite: Sprite2D
var save_path := "user://progress.cfg"
var language := "zh_CN"
var menu_back: Callable
const Chinese = preload("res://scripts/chinese.gd")
const UI_FONT = preload("res://assets/fonts/cloudberry-ui.ttf")

func loc(message: String) -> String:
	return Chinese.TEXT.get(message, message) if language == "zh_CN" else message

func _ready() -> void:
	options.game = self
	options.setup_input()
	Input.joy_connection_changed.connect(controller_connection_changed)
	if "--test" in OS.get_cmdline_user_args():
		save_path = "res://tests/test_progress.cfg"
	else:
		load_progress()
	options.apply_audio()
	var bg_layer := CanvasLayer.new()
	bg_layer.layer = -10
	add_child(bg_layer)
	var bg := Backdrop.new()
	bg.game = self
	bg_layer.add_child(bg)
	world = Node2D.new()
	add_child(world)
	var ui := CanvasLayer.new()
	ui.layer = 10
	add_child(ui)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(hud)
	overlay = Control.new()
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.add_child(overlay)
	music = AudioStreamPlayer.new()
	music.stream = load("res://assets/audio/music.mp3")
	music.stream.loop = true
	music.volume_db = linear_to_db(music_volume * 0.55)
	add_child(music)
	music.play()
	show_title()

func tex(group: String, file: String) -> Texture2D:
	var path := "res://assets/art/%s/Default/%s.png" % [group, file]
	if not texture_cache.has(path):
		texture_cache[path] = load(path)
	return texture_cache[path]

func sprite(file: String, pos: Vector2, group := "Tiles", size := Vector2(64, 64)) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex(group, file)
	s.position = pos
	s.scale = size / s.texture.get_size()
	world.add_child(s)
	return s

func sound(name_: String) -> void:
	var s := AudioStreamPlayer.new()
	s.stream = load("res://assets/audio/sfx_%s.ogg" % name_)
	s.volume_db = linear_to_db(maxf(effects_volume, 0.0001)) - 7
	add_child(s)
	s.finished.connect(s.queue_free)
	s.play()

func saved_int(value: Variant, fallback: int, maximum: int = 2147483647) -> int:
	return clampi(value, 0, maximum) if value is int else fallback

func saved_number(value: Variant, fallback: float, maximum: float) -> float:
	return clampf(float(value), 0, maximum) if (value is float or value is int) and is_finite(float(value)) else fallback

func load_progress() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(save_path) != OK: return
	language = "en" if cfg.get_value("ui", "language", "zh_CN") == "en" else "zh_CN"
	unlocked = saved_int(cfg.get_value("game", "unlocked", 0), 0, LEVEL_NAMES.size() - 1)
	completed = cfg.get_value("game", "completed", false) is bool and cfg.get_value("game", "completed", false)
	total_coins = saved_int(cfg.get_value("game", "total_coins", 0), 0)
	total_gems = saved_int(cfg.get_value("game", "total_gems", 0), 0)
	lives = saved_int(cfg.get_value("game", "lives", 3), 3, MAX_LIVES)
	var schema := saved_int(cfg.get_value("game", "schema", 1), 9)
	if schema == 0: schema = 9
	if schema < 8 and completed:
		unlocked = maxi(unlocked, int({1: 3, 2: 8, 3: 13, 4: 18, 5: 23, 6: 28, 7: 100}.get(schema, 3)))
		completed = false
	elif schema == 8 and completed:
		unlocked = maxi(unlocked, Levels.FIRST_EXPERT)
		completed = false
	banked_trails.clear()
	best_gems.clear()
	best_defeats.clear()
	practice_unlocked.clear()
	expedition_times.clear()
	assisted_times.clear()
	challenge_awards.clear()
	for index in range(LEVEL_NAMES.size()):
		var key := str(index)
		var gems: Variant = saved_entry(cfg, "game", "best_gems", key)
		if gems != null: best_gems[key] = saved_int(gems, 0, 3)
		var defeats := saved_int(saved_entry(cfg, "game", "best_defeats", key), 0)
		if defeats > 0: best_defeats[key] = defeats
		var banked: Variant = saved_entry(cfg, "game", "banked_trails", key)
		if banked is Array and banked.size() == 2:
			banked_trails[key] = [saved_int(banked[0], 0), saved_int(banked[1], 0, 3)]
		elif schema < 3 and best_gems.has(key):
			banked_trails[key] = [0, best_gems[key]]
			total_gems += int(best_gems[key])
		var section: Variant = saved_entry(cfg, "expedition", "practice", key)
		if section is int:
			var last_room: int = 2 if index < Levels.FIRST_EXPERT else Levels.Expert.LAYOUTS[index - Levels.FIRST_EXPERT].size() - 1
			practice_unlocked[key] = saved_int(section, 0, last_room)
		load_time(cfg, "times", key, expedition_times)
		for mask in range(1, 8):
			load_time(cfg, "assisted_times", "%d:%d" % [index, mask], assisted_times)
	for page in range(CHALLENGE_COUNT):
		var award: Variant = saved_entry(cfg, "expedition", "challenge_awards", str(page))
		if award is int: challenge_awards[str(page)] = saved_int(award, 0, 7)
	coins_spent = saved_int(cfg.get_value("economy", "coins_spent", 0), 0, total_coins)
	gems_spent = saved_int(cfg.get_value("economy", "gems_spent", 0), 0, total_gems)
	music_volume = saved_number(cfg.get_value("audio", "music", 0.55), 0.55, 1.0)
	effects_volume = saved_number(cfg.get_value("audio", "effects", 0.8), 0.8, 1.0)
	options.load_from(cfg)

func saved_entry(cfg: ConfigFile, section: String, field: String, key: String) -> Variant:
	var data: Variant = cfg.get_value(section, field, {})
	return data.get(key) if data is Dictionary else null

func load_time(cfg: ConfigFile, field: String, key: String, records: Dictionary) -> void:
	var seconds := saved_number(saved_entry(cfg, "expedition", field, key), 0.0, 2147483647)
	if seconds > 0: records[key] = seconds

func save_progress() -> Error:
	var cfg := ConfigFile.new()
	cfg.set_value("ui", "language", language)
	cfg.set_value("game", "schema", 9)
	cfg.set_value("game", "total_coins", total_coins)
	cfg.set_value("game", "total_gems", total_gems)
	cfg.set_value("game", "banked_trails", banked_trails)
	cfg.set_value("game", "lives", lives)
	cfg.set_value("expedition", "practice", practice_unlocked)
	cfg.set_value("expedition", "times", expedition_times)
	cfg.set_value("expedition", "assisted_times", assisted_times)
	cfg.set_value("expedition", "challenge_awards", challenge_awards)
	options.save_to(cfg)
	cfg.set_value("economy", "coins_spent", coins_spent)
	cfg.set_value("economy", "gems_spent", gems_spent)
	cfg.set_value("game", "best_gems", best_gems)
	cfg.set_value("game", "best_defeats", best_defeats)
	cfg.set_value("game", "unlocked", unlocked)
	cfg.set_value("game", "completed", completed)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "effects", effects_volume)
	return cfg.save(save_path)

func box(color: Color, radius := 20) -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = color
	b.set_corner_radius_all(radius)
	b.content_margin_left = 24
	b.content_margin_right = 24
	b.content_margin_top = 12
	b.content_margin_bottom = 12
	return b

func label(text_: String, size: int, color := Color("173e43")) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", UI_FONT)
	l.text = loc(text_)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func button(text_: String, callback: Callable) -> Button:
	var b := Button.new()
	b.add_theme_font_override("font", UI_FONT)
	b.text = loc(text_)
	b.custom_minimum_size = Vector2(300, 46)
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", Color("173e43"))
	b.add_theme_color_override("font_hover_color", Color("173e43"))
	b.add_theme_color_override("font_focus_color", Color("173e43"))
	b.add_theme_stylebox_override("normal", box(Color("e5eee3"), 12))
	b.add_theme_stylebox_override("hover", box(Color("f8d77f"), 12))
	b.add_theme_stylebox_override("pressed", box(Color("efb865"), 12))
	var focus := box(Color(0, 0, 0, 0), 12)
	focus.set_border_width_all(3)
	focus.border_color = Color("ce7844")
	b.add_theme_stylebox_override("focus", focus)
	b.pressed.connect(func(): sound("select"); callback.call())
	return b

func clear_ui() -> void:
	for child in overlay.get_children():
		overlay.remove_child(child)
		child.queue_free()
	overlay.show()

func panel(title_: String, subtitle: String) -> VBoxContainer:
	clear_ui()
	var veil := ColorRect.new()
	veil.color = Color(0.05, 0.16, 0.19, 0.45)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(veil)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = 520
	p.add_theme_stylebox_override("panel", box(Color("fffaf0"), 24))
	center.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	p.add_child(v)
	var heading := label(title_, 36)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(heading)
	var sub := label(subtitle, 18, Color("57716b"))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(sub)
	return v

func show_title() -> void:
	challenge_page = -1
	trail_index = -1
	trail_sections = []
	level_index = 0
	menu_back = Callable()
	mode = "menu"
	build_level(0)
	mode = "menu"
	hud.hide()
	clear_ui()
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 40)
	overlay.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	column.add_child(label("A LITTLE ADVENTURE, A BIG BLUE SKY", 18, Color("426e64")))
	column.add_child(label("Cloudberry\nRun", 60))
	column.add_child(label(loc("%d trails to explore.") % Campaign.TRAILS.size(), 24))
	var gap := Control.new()
	gap.custom_minimum_size.y = 10
	column.add_child(gap)
	var start := button("Continue adventure  →" if unlocked > 0 else "Let's go!  →", func(): start_trail(Campaign.trail_for_section(unlocked)))
	start.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	column.add_child(start)
	for spec in [["Choose a trail", show_levels], ["Settings", show_settings], ["Credits", show_credits], ["Quit", func(): get_tree().quit()]]:
		if OS.has_feature("web") and spec[0] == "Quit": continue
		var b := button(spec[0], spec[1])
		b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		column.add_child(b)
	start.grab_focus()
	var hero := TextureRect.new()
	hero.texture = load("res://assets/branding/logo.png")
	hero.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero.position = Vector2(850, 300)
	hero.size = Vector2(260, 260)
	hero.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(hero)

func show_levels(page := -1) -> void:
	menu_back = show_title
	var final_page := Campaign.PAGE_ENDS.size() - 1
	var frontier := Campaign.trail_for_section(unlocked)
	var current := Campaign.page_for_trail(frontier) if page < 0 else clampi(page, 0, final_page)
	var first := 0 if current == 0 else Campaign.trail_for_section(Campaign.PAGE_ENDS[current - 1]) + 1
	var end := Campaign.trail_for_section(Campaign.PAGE_ENDS[current]) + 1
	var caption := "%d–%d / %d" % [first + 1, end, Campaign.TRAILS.size()]
	var v := panel("Pick your trail", caption)
	v.add_theme_constant_override("separation", 8)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 16)
	grid.add_theme_constant_override("v_separation", 7)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(1112, 370)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	v.add_child(scroll)
	scroll.add_child(grid)
	var choices: Array[Button] = []
	for i in range(first, end):
		var index := i
		var status := loc("locked")
		if i <= frontier:
			status = loc("%d/%d gems") % [Campaign.record_total(i, best_gems), Campaign.gem_total(i)]
			var defeats := Campaign.record_total(i, best_defeats)
			if defeats > 0: status += "  ·  " + loc("Best defeats %d") % defeats
		var name := loc(Campaign.TRAILS[i][0])
		var expert := Campaign.is_expert(i)
		if expert: name = loc("High difficulty") + " · " + name
		var b := button("%02d   %s\n%s" % [i + 1, name, status], start_trail.bind(index))
		b.add_theme_font_size_override("font_size", 18)
		if expert:
			b.add_theme_color_override("font_color", Color("8c3f36"))
			b.add_theme_color_override("font_disabled_color", Color("785852"))
			b.add_theme_stylebox_override("normal", box(Color("f6e0d6"), 12))
			b.add_theme_stylebox_override("disabled", box(Color("e8dad4"), 12))
		for state in ["normal", "hover", "pressed", "focus", "disabled"]:
			var style := b.get_theme_stylebox(state).duplicate() as StyleBox
			style.content_margin_top = 7
			style.content_margin_bottom = 7
			b.add_theme_stylebox_override(state, style)
		b.custom_minimum_size = Vector2(350, 54)
		b.disabled = i > frontier
		grid.add_child(b)
		choices.append(b)
	var navigation := HBoxContainer.new()
	navigation.add_theme_constant_override("separation", 12)
	v.add_child(navigation)
	var previous := button("Previous chapter", func(): show_levels(current - 1))
	var next := button("Next chapter", func(): show_levels(current + 1))
	var back := button("Back  /  B", show_title)
	previous.disabled = current == 0
	next.disabled = current == final_page
	for item in [previous, next, back]:
		item.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		navigation.add_child(item)
	var challenge_button := button(challenge_summary(current), start_challenge.bind(current))
	challenge_button.disabled = not challenge_unlocked(current)
	v.add_child(challenge_button)
	var selected := choices[clampi(frontier - first, 0, choices.size() - 1)]
	if selected.disabled:
		previous.grab_focus()
	else:
		selected.grab_focus()
		await get_tree().process_frame
		if is_instance_valid(selected) and selected.is_inside_tree() and selected.has_focus():
			scroll.ensure_control_visible(selected)

func challenge_unlocked(page: int) -> bool:
	if page < 0 or page >= CHALLENGE_COUNT: return false
	var end := (page + 1) * LEGACY_CHAPTER_SIZE
	return unlocked >= end

func challenge_summary(page: int) -> String:
	if not challenge_unlocked(page):
		return loc("Chapter challenge unlocks after trail %d.") % (Campaign.trail_for_section((page + 1) * LEGACY_CHAPTER_SIZE - 1) + 1)
	var awards := int(challenge_awards.get(str(page), 0))
	var count := int(bool(awards & 1)) + int(bool(awards & 2)) + int(bool(awards & 4))
	return loc("Chapter challenge  ·  %d/3 medals") % count

func start_challenge(page: int) -> void:
	if challenge_unlocked(page):
		start_level((page + 1) * LEGACY_CHAPTER_SIZE - 1, false, -1, page)

func finish_challenge() -> void:
	mode = "challenge_complete"
	var page := challenge_page
	menu_back = func(): show_levels(page)
	var earned := 1
	if not run_damaged: earned |= 2
	if gems_collected == 3: earned |= 4
	var key := str(page)
	challenge_awards[key] = int(challenge_awards.get(key, 0)) | earned
	save_progress()
	sound("magic")
	var v := panel("Challenge complete", challenge_summary(page))
	for goal in [["Finish the challenge", 1], ["Finish without damage", 2], ["Collect all three gems", 4]]:
		var mark := "✓" if int(challenge_awards[key]) & int(goal[1]) else "–"
		v.add_child(label("%s  %s" % [mark, loc(goal[0])], 20))
	var again := button("Replay challenge", start_challenge.bind(page))
	v.add_child(again)
	again.grab_focus()
	v.add_child(button("Back  /  B", menu_back))

func show_settings() -> void:
	if mode != "settings":
		menu_back = show_pause if mode == "paused" else show_title
	mode = "settings"
	var v := panel("Settings", "")
	var language_button := button("语言 / Language    简体中文" if language == "zh_CN" else "Language / 语言    English", toggle_language)
	language_button.name = "Language"
	v.add_child(language_button)
	var return_to_game := menu_back
	v.add_child(button("Controls", func(): options.show_controls(options.using_gamepad, return_to_game)))
	v.add_child(button("Sound", func(): options.show_audio(return_to_game)))
	v.add_child(button("Assists", func(): options.show_assists(return_to_game)))
	v.add_child(button("Toggle fullscreen", toggle_fullscreen))
	var back := button("Back  /  B", menu_back)
	v.add_child(back)
	back.grab_focus()

func toggle_language() -> void:
	language = "en" if language == "zh_CN" else "zh_CN"
	save_progress()
	build_hud()
	show_settings()
	var language_button := overlay.find_child("Language", true, false) as Button
	language_button.grab_focus()

func show_credits() -> void:
	menu_back = show_title
	var v := panel("Made for the joy of jumping", "Cloudberry Run  /  0.10.0")
	v.add_child(label("Art & sound effects  ·  Kenney\nNew Platformer Pack 1.0  ·  CC0\n\nMusic  ·  Mopz\nPlatformer music / lsc_ingame  ·  CC0\n\nFull sources and licenses: assets/CREDITS.txt", 20))
	var b := button("Back to the meadow", show_title)
	v.add_child(b)
	b.grab_focus()

func start_trail(index: int, carry_power := false) -> void:
	start_level(Campaign.TRAILS[index][2][0], carry_power, -1, -1, index)

func start_level(index: int, carry_power := false, practice := -1, challenge := -1, trail := -1) -> void:
	if lives == 0 and practice < 0 and challenge < 0: lives = 3
	challenge_page = challenge
	trail_index = trail
	trail_sections = Campaign.TRAILS[trail][2] if trail >= 0 else []
	section_scores.clear()
	section_start_score = Vector3i.ZERO
	run_assists = options.assists
	run_damaged = false
	if not carry_power: reset_powers()
	coins = 0
	gems_collected = 0
	enemies_defeated = 0
	hearts = 3
	elapsed = 0
	load_section(index)
	if practice >= 0: expedition.start_practice(practice)
	mode = "playing"
	overlay.hide()
	hud.show()

func load_section(index: int) -> void:
	level_index = index
	clock = 0
	checkpoint_active = false
	checkpoint = Vector2(140, 520)
	build_level(index)
	section_banner_time = 3.0 if trail_sections.size() > 1 else 0.0

func continue_trail() -> void:
	if mode != "transition": return
	load_section(trail_sections[section_scores.size()])
	mode = "playing"
	var fade := ColorRect.new()
	fade.color = Color(0.09, 0.18, 0.21, 0.75)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var reveal := fade.create_tween()
	reveal.tween_property(fade, "color:a", 0.0, 0.28)
	reveal.tween_callback(fade.queue_free)

func trail_title() -> String:
	if challenge_page >= 0: return "Chapter challenge"
	return Campaign.TRAILS[trail_index][0] if trail_index >= 0 else LEVEL_NAMES[level_index]

func trail_number() -> int:
	if challenge_page >= 0: return challenge_page + 1
	return trail_index + 1 if trail_index >= 0 else level_index + 1

func gem_goal() -> int:
	return Campaign.gem_total(trail_index) if trail_index >= 0 else 3

func has_next_section() -> bool:
	return section_scores.size() + 1 < trail_sections.size()

func finish_hint() -> String:
	return loc("Follow the yellow flag into the next section." if has_next_section() else "Run to the green flag.")

func add_finish_flag(y: float, size: float) -> void:
	var flag := "flag_yellow_a" if has_next_section() else "flag_green_a"
	sprite(flag, Vector2(goal_x, y), "Tiles", Vector2(size, size))

func restart_trail() -> void:
	if trail_index >= 0: start_trail(trail_index)
	else: start_level(level_index)

func build_level(index: int) -> void:
	for child in world.get_children():
		child.free()
	enemies.clear()
	pickups.clear()
	hazards.clear()
	movers.clear()
	particles.clear()
	power_items.clear()
	shots.clear()
	shot_cooldown = 0
	camera_x = 0
	course = null
	flight = null
	dive = null
	city = null
	journey = null
	expedition = null
	goal_x = 4540
	level_width = 4800
	if index >= Levels.FIRST_EXPEDITION or challenge_page >= 0:
		expedition = ExpeditionRoute.new()
		expedition.game = self
		world.add_child(expedition)
		if challenge_page >= 0:
			expedition.build_challenge(challenge_page)
		elif index >= Levels.FIRST_EXPERT:
			expedition.build_expert(index - Levels.FIRST_EXPERT)
		else:
			expedition.build(index - Levels.FIRST_EXPEDITION)
		spawn_player()
		return
	if index >= Levels.FIRST_CURVES and index < Levels.FIRST_CURVES + 5:
		city = City.new()
		city.game = self
		world.add_child(city)
		city.build(index - Levels.FIRST_CURVES, true)
		spawn_player()
		return
	if index >= Levels.FIRST_GUSTS and index < Levels.FIRST_GUSTS + 5:
		flight = Flight.new()
		flight.game = self
		world.add_child(flight)
		flight.build(index - Levels.FIRST_GUSTS, true)
		spawn_player()
		return
	if index >= Levels.FIRST_TIDES and index < Levels.FIRST_TIDES + 5:
		dive = Dive.new()
		dive.game = self
		world.add_child(dive)
		dive.build(index - Levels.FIRST_TIDES, true)
		spawn_player()
		return
	if index >= Levels.FIRST_JOURNEY:
		journey = Journey.new()
		journey.game = self
		world.add_child(journey)
		journey.build(index - Levels.FIRST_JOURNEY)
		spawn_player()
		return
	if index >= Levels.FIRST_CITY:
		city = City.new()
		city.game = self
		world.add_child(city)
		city.build(index - Levels.FIRST_CITY)
		spawn_player()
		return
	if index >= Levels.FIRST_DIVE:
		dive = Dive.new()
		dive.game = self
		world.add_child(dive)
		dive.build(index - Levels.FIRST_DIVE)
		spawn_player()
		return
	if index >= Levels.FIRST_FLIGHT:
		flight = Flight.new()
		flight.game = self
		world.add_child(flight)
		flight.build(index - Levels.FIRST_FLIGHT)
		spawn_player()
		return
	if index >= 3:
		course = Course.new()
		course.game = self
		world.add_child(course)
		var spec := Levels.course(index)
		level_width = spec.length * 64
		course.build(spec, THEMES[index])
		spawn_player()
		for item in spec.get("powers", []):
			add_power(int(item[0]), item[1])
		return
	var gaps: Array = [[18, 19], [39, 40], [58, 59]]
	if index == 1:
		gaps = [[17, 19], [35, 37], [53, 55]]
	elif index == 2:
		gaps = [[17, 20], [34, 38], [53, 57]]
	for x in range(75):
		var hole := false
		for gap in gaps:
			if x >= gap[0] and x <= gap[1]: hole = true
		if hole: continue
		platform(Rect2(x * 64, 608, 64, 192), THEMES[index], true)
		if x % 7 == 3:
			sprite("bush" if index != 1 else "cactus", Vector2(x * 64 + 32, 576))
	for data in [[6, 528, 5], [12, 448, 3], [23, 528, 5], [29, 448, 3], [43, 528, 5], [49, 448, 3], [61, 528, 5], [67, 448, 3]]:
		platform(Rect2(data[0] * 64, data[1], data[2] * 64, 32), THEMES[index], false, true)
		for j in range(data[2]):
			add_pickup(Vector2(data[0] * 64 + j * 64 + 32, data[1] - 50), false)
	for x in [4, 5, 9, 10, 22, 27, 32, 42, 47, 60, 68, 69]:
		add_pickup(Vector2(x * 64 + 32, 560), false)
	for p in [Vector2(880, 395), Vector2(1940, 395), Vector2(3230, 395)]:
		add_pickup(p, true)
	for data in [[700, 580, 650, 1050], [1650, 580, 1430, 1950], [2920, 580, 2820, 3220], [4350, 580, 4288, 4470]]:
		var s := sprite("slime_normal_walk_a", Vector2(data[0], data[1]), "Enemies")
		enemies.append({"node": s, "left": data[2], "right": data[3], "direction": -1.0, "alive": true})
	if index > 0:
		for x in [10, 31, 46, 69]:
			sprite("spikes", Vector2(x * 64 + 32, 582))
			hazards.append(Rect2(x * 64 + 8, 584, 48, 24))
	if index == 2:
		for x in [18, 35, 54]:
			var p := AnimatableBody2D.new()
			p.position = Vector2(x * 64, 520)
			world.add_child(p)
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = Vector2(128, 24)
			col.shape = shape
			p.add_child(col)
			for dx in [-32, 32]:
				var tile := Sprite2D.new()
				tile.texture = tex("Tiles", "bridge")
				tile.position.x = dx
				p.add_child(tile)
			movers.append({"node": p, "origin": p.position})
	checkpoint_sprite = sprite("flag_blue_a", Vector2(2688, 546), "Tiles", Vector2(96, 96))
	sprite("sign_right", Vector2(240, 576))
	add_finish_flag(512, 160)
	spawn_player()
	if index == 0:
		add_power(5, "grow")
		add_power(15, "red")
		add_power(25, "blaster")

func spawn_player() -> void:
	player = Player.new()
	player.game = self
	player.position = checkpoint
	world.add_child(player)
	camera = Camera2D.new()
	camera.position = Vector2(640, 360)
	world.add_child(camera)
	build_hud()

func platform(rect: Rect2, theme_: String, ground := false, one_way := false) -> void:
	var body := StaticBody2D.new()
	body.position = rect.position + rect.size / 2
	world.add_child(body)
	var col := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	col.shape = shape
	body.add_child(col)
	col.one_way_collision = one_way
	for x in range(int(rect.size.x / 64)):
		var filename := "terrain_%s_block_top" % theme_ if ground else "terrain_%s_horizontal_middle" % theme_
		sprite(filename, rect.position + Vector2(x * 64 + 32, 32))
		if ground:
			for y in range(1, 3):
				sprite("terrain_%s_block_center" % theme_, rect.position + Vector2(x * 64 + 32, y * 64 + 32))

func add_pickup(pos: Vector2, gem: bool) -> void:
	var s := sprite("gem_red" if gem else "coin_gold", pos, "Tiles", Vector2(44, 44))
	pickups.append({"node": s, "origin": pos, "taken": false, "gem": gem})

func build_hud() -> void:
	for child in hud.get_children(): child.free()
	var p := PanelContainer.new()
	p.position = Vector2(28, 24)
	p.add_theme_stylebox_override("panel", box(Color("fffaf0"), 16))
	hud.add_child(p)
	hud_label = label("", 23)
	p.add_child(hud_label)
	var title := "%02d / %s" % [trail_number(), loc(trail_title()).to_upper()]
	if level_index >= Levels.FIRST_EXPERT:
		title += "\n" + loc("High difficulty")
	elif trail_sections.size() > 1:
		title += "\n" + loc("Section %d/%d") % [mini(section_scores.size() + 1, trail_sections.size()), trail_sections.size()]
	var top := label(title, 20)
	top.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	top.position = Vector2(750, 31)
	top.size.x = 502
	hud.add_child(top)
	hint_label = label("", 18)
	hint_label.position = Vector2(28, 638)
	hint_label.size = Vector2(1224, 52)
	hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	controls_label = label("", 17)
	controls_label.position = Vector2(28, 685)
	options.last_hint = ""
	hud.add_child(controls_label)
	if level_index >= Levels.FIRST_CITY + 3:
		for caption in [top, hint_label, controls_label]:
			caption.add_theme_color_override("font_color", Color("fff5df"))
			caption.add_theme_color_override("font_outline_color", Color("243048"))
			caption.add_theme_constant_override("outline_size", 4)
	hud.add_child(hint_label)

func show_pause() -> void:
	menu_back = resume
	mode = "paused"
	var v := panel("Take a breather", trail_title())
	var b := button("Back to the trail", resume)
	v.add_child(b)
	b.grab_focus()
	v.add_child(button("Restart from checkpoint", func(): respawn(false); resume()))
	if expedition != null and expedition.time_trial:
		v.add_child(button("Practice a section", show_practice_menu))
	if not side_attempt(): v.add_child(button("Exchange lives", func(): show_life_exchange(false)))
	v.add_child(button("Settings", show_settings))
	v.add_child(button("Trail selection", func(): mode = "menu"; show_levels(challenge_page if trail_index < 0 else Campaign.page_for_trail(trail_index))))
	v.add_child(button("Main menu", show_title))

func show_practice_menu() -> void:
	mode = "practice_menu"
	menu_back = show_pause
	var v := panel("Practice a section", "Practice starts a separate attempt without rewards.")
	var last := mini(int(practice_unlocked.get(str(level_index), 0)), expedition.rooms.size() - 1)
	for section in range(last + 1):
		var index := section
		var choice := button(loc("Section %d") % (index + 1), func():
			start_level(level_index, false, index, -1, trail_index))
		v.add_child(choice)
		if section == 0: choice.grab_focus()
	v.add_child(button("Back  /  B", show_pause))

func show_practice_complete() -> void:
	mode = "practice_complete"
	menu_back = show_practice_menu
	var v := panel("Section complete", "Start a full run to record a time.")
	var replay := button("Practice a section", show_practice_menu)
	v.add_child(replay)
	replay.grab_focus()
	v.add_child(button("Start full run", restart_trail))


func resume() -> void:
	mode = "playing"
	overlay.hide()

func respawn(recover := true) -> void:
	player.position = checkpoint
	player.velocity = Vector2.ZERO
	player.buffered = 0
	player.coyote = 0
	if recover:
		player.invincible = 1.8
		hearts = 3
	if course != null: course.reset_mechanisms()
	if flight != null: flight.reset_after_respawn()
	if dive != null: dive.reset_after_respawn()
	if city != null: city.reset_after_respawn()
	if journey != null: journey.reset_after_respawn()
	if expedition != null: expedition.reset_after_respawn()

# Returns true if the current movement step must stop after a life is lost.
func hurt(fall := false) -> bool:
	if expedition != null and expedition.expert >= 0 and expedition.active: fall = true
	if (player.invincible > 0 or red_time > 0) and not fall: return false
	run_damaged = true
	if powered_up and not fall:
		powered_up = false
		player.invincible = 1.6
		sound("hurt")
		return false
	hearts -= 1
	sound("hurt")
	burst(player.position, Color("f18b93"))
	if hearts > 0 and not fall:
		player.invincible = 1.6
		player.velocity = Vector2(-player.facing * 220, -280)
		return false
	reset_powers()
	if side_attempt():
		respawn()
		return true
	lives -= 1
	save_progress()
	if lives == 0:
		show_game_over()
	else:
		respawn()
	return true

func show_game_over() -> void:
	mode = "game_over"
	menu_back = show_title
	var menu := panel("Out of lives", "Exchange a life to continue from the checkpoint.")
	var retry := button("Play this trail again", func(): lives = 3; restart_trail(); save_progress())
	menu.add_child(label(loc("Enemies defeated %d") % enemies_defeated, 21))
	menu.add_child(button("Exchange lives", func(): show_life_exchange(true)))
	menu.add_child(retry)
	menu.add_child(button("Main menu", func(): lives = 3; show_title(); save_progress()))
	retry.grab_focus()

func available_coins() -> int:
	return total_coins - coins_spent

func available_gems() -> int:
	return total_gems - gems_spent

func show_life_exchange(from_game_over: bool, feedback := "") -> void:
	if side_attempt(): return
	mode = "life_exchange"
	menu_back = show_game_over if from_game_over else show_pause
	var v := panel("Exchange lives", loc("Lives %d/%d  ·  Available coins %d  ·  Available gems %d") % [lives, MAX_LIVES, available_coins(), available_gems()])
	v.add_child(label(loc("Lifetime  %d coins  ·  %d gems") % [total_coins, total_gems], 18))
	for use_gems in [false, true]:
		var price := GEMS_PER_LIFE if use_gems else COINS_PER_LIFE
		var text_ := loc("Spend %d gems for 1 life" if use_gems else "Spend %d coins for 1 life") % price
		var purchase := button(text_, func():
			if not exchange_life(use_gems):
				show_life_exchange(from_game_over, "Could not save the exchange.")
			elif from_game_over:
				respawn()
				resume()
			else:
				show_life_exchange(false, "One life added."))
		purchase.disabled = lives >= MAX_LIVES or (available_gems() if use_gems else available_coins()) < price
		v.add_child(purchase)
		if not purchase.disabled and get_viewport().gui_get_focus_owner() == null:
			purchase.grab_focus()
	if lives >= MAX_LIVES:
		v.add_child(label("Life limit reached.", 19))
	elif feedback != "":
		v.add_child(label(feedback, 19))
	elif available_coins() < COINS_PER_LIFE and available_gems() < GEMS_PER_LIFE:
		v.add_child(label("Complete trails to earn more coins and gems.", 19))
	var back := button("Back  /  B", menu_back)
	v.add_child(back)
	if get_viewport().gui_get_focus_owner() == null:
		back.grab_focus()

func exchange_life(use_gems: bool) -> bool:
	if side_attempt() or lives >= MAX_LIVES: return false
	if use_gems:
		if available_gems() < GEMS_PER_LIFE: return false
		gems_spent += GEMS_PER_LIFE
	else:
		if available_coins() < COINS_PER_LIFE: return false
		coins_spent += COINS_PER_LIFE
	lives += 1
	if save_progress() != OK:
		lives -= 1
		if use_gems: gems_spent -= GEMS_PER_LIFE
		else: coins_spent -= COINS_PER_LIFE
		return false
	sound("magic")
	return true


func side_attempt() -> bool:
	return challenge_page >= 0 or (expedition != null and expedition.practicing)

func can_fire() -> bool:
	return blaster and (city == null or not city.driving) and (flight == null or not flight.mounted) and (journey == null or not journey.riding) and (expedition == null or not expedition.active)

func finish_level() -> void:
	if mode != "playing" or (expedition != null and expedition.practicing): return
	if challenge_page >= 0:
		finish_challenge()
		return
	if expedition != null and expedition.time_trial and expedition.complete():
		var key := str(level_index) if run_assists == 0 else "%d:%d" % [level_index, run_assists]
		var records := expedition_times if run_assists == 0 else assisted_times
		records[key] = minf(float(records.get(key, elapsed)), elapsed)
	var campaign_end := level_index
	if trail_index >= 0:
		var section_finished := Vector3i(coins, gems_collected, enemies_defeated)
		section_scores.append(section_finished - section_start_score)
		section_start_score = section_finished
		if section_scores.size() < trail_sections.size():
			mode = "transition"
			sound("magic")
			continue_trail.call_deferred()
			return
		for index in range(trail_sections.size()):
			bank_section(trail_sections[index], section_scores[index])
		campaign_end = Campaign.TRAILS[trail_index][1]
	else:
		bank_section(level_index, Vector3i(coins, gems_collected, enemies_defeated))
	menu_back = show_title
	mode = "won"
	var final_trail := campaign_end == LEVEL_NAMES.size() - 1
	unlocked = maxi(unlocked, mini(campaign_end + 1, LEVEL_NAMES.size() - 1))
	if final_trail: completed = true
	save_progress()
	sound("magic")
	var v := panel("Every trail, a little brighter." if final_trail else "A pocketful of sunshine!", loc("TRAIL %02d COMPLETE  ·  %d coins  ·  %02d:%02d") % [trail_number(), coins, int(elapsed) / 60, int(elapsed) % 60])
	var b := button("Back home  →" if final_trail else "Next trail  →", func():
		if final_trail: show_title()
		elif trail_index >= 0: start_trail(trail_index + 1, true)
		else: start_level(level_index + 1, true))
	v.add_child(b)
	b.grab_focus()
	var collection := loc("Hidden gems this trail: %d / %d") % [gems_collected, gem_goal()]
	var best := Campaign.record_total(trail_index, best_defeats) if trail_index >= 0 else int(best_defeats.get(str(level_index), 0))
	var defeats := loc("Enemies defeated %d  ·  Best %d") % [enemies_defeated, best]
	v.add_child(label(collection + "\n" + defeats, 21))
	if expedition != null and expedition.time_trial:
		var key := str(level_index) if run_assists == 0 else "%d:%d" % [level_index, run_assists]
		var records := expedition_times if run_assists == 0 else assisted_times
		if records.has(key):
			var title := "Best full run: %.2fs" if run_assists == 0 else "Best assisted run: %.2fs"
			v.add_child(label(loc(title) % records[key], 21))
	if final_trail:
		var total := 0
		var maximum := 0
		for index in range(Campaign.TRAILS.size()):
			total += Campaign.record_total(index, best_gems)
			maximum += Campaign.gem_total(index)
		v.add_child(label(loc("ALL %d TRAILS COMPLETE  /  Collection: %d / %d gems") % [Campaign.TRAILS.size(), total, maximum], 21))
		if journey != null and journey.sprint_result() >= 0:
			v.add_child(label(loc("Final sprint: %.2fs") % journey.sprint_result(), 21))
		celebration_time = 0
		var celebration := label("WELCOME HOME, CLOUDBERRY!", 26, Color("ba5a72"))
		v.add_child(celebration)
		var tween := create_tween().set_loops()
		tween.tween_property(celebration, "modulate:a", 0.55, 0.7)
		tween.tween_property(celebration, "modulate:a", 1.0, 0.7)
		celebration.tree_exiting.connect(tween.kill)
	v.add_child(button("Play this trail again", restart_trail))
	v.add_child(button("Choose a trail", func(): mode = "menu"; show_levels()))

func bank_section(index: int, score: Vector3i) -> void:
	var key := str(index)
	var record: Array = banked_trails.get(key, [0, 0])
	total_coins += maxi(0, score.x - int(record[0]))
	total_gems += maxi(0, score.y - int(record[1]))
	banked_trails[key] = [maxi(score.x, int(record[0])), maxi(score.y, int(record[1]))]
	best_gems[key] = maxi(int(best_gems.get(key, 0)), score.y)
	if score.z > int(best_defeats.get(key, 0)): best_defeats[key] = score.z

func toggle_fullscreen() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func controller_connection_changed(_device: int, connected: bool) -> void:
	if connected: return
	if Input.get_connected_joypads().is_empty(): options.using_gamepad = false
	if mode == "playing": show_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and mode == "playing":
		show_pause()

func _input(event: InputEvent) -> void:
	options.track_input_device(event)
	if options.capture_event(event): get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and mode != "playing" and menu_back.is_valid():
		menu_back.call()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("fullscreen"):
		toggle_fullscreen()
	if event.is_action_pressed("pause"):
		if mode == "playing": show_pause()
		elif mode == "paused": resume()
	if event.is_action_pressed("restart") and mode == "playing": respawn(false)

func _physics_process(dt: float) -> void:
	if mode == "won" and level_index == LEVEL_NAMES.size() - 1:
		celebration_time += dt
		if celebration_time < 6 and int(celebration_time * 8) != int((celebration_time - dt) * 8):
			burst(Vector2(camera.position.x + randf_range(-500, 500), randf_range(100, 320)), Color("f5cf6e"))
		update_particles(dt)
	if mode != "playing": return
	clock += dt
	elapsed += dt
	run_assists |= options.assists
	camera.position.x = lerpf(camera.position.x, clampf(player.position.x + 160, 640, level_width - 640), 1 - exp(-6 * dt))
	camera_x = camera.position.x - 640
	hud_label.text = loc("Lives %d  |  %s") % [lives, "♥".repeat(hearts) + "♡".repeat(3 - hearts)]
	if side_attempt():
		hud_label.text = "♥".repeat(hearts) + "♡".repeat(3 - hearts)
	hud_label.text += "\n" + loc("This trail  %d coins  ·  %d/%d gems  ·  %d defeats") % [coins, gems_collected, gem_goal(), enemies_defeated]
	if not side_attempt():
		hud_label.text += "\n" + loc("Wallet  %d coins  ·  %d gems") % [available_coins(), available_gems()]
	if red_time > 0: hud_label.text += loc("  |  Red %ds") % ceili(red_time)
	if expedition != null and expedition.expert >= 0 and expedition.active:
		hud_label.text += "\n" + loc("Room %d/%d  ·  %.1fs left") % [expedition.section + 1, expedition.rooms.size(), expedition.time_remaining()]
	if flight != null:
		flight.fly(dt)
		if mode != "playing": return
	if dive != null:
		dive.swim(dt)
		if mode != "playing": return
	if city != null:
		city.drive(dt)
		if mode != "playing": return
	if journey != null: journey.update_route(dt)
	if expedition != null: expedition.step(dt)
	if mode != "playing": return
	options.update_play_hint()
	update_powerups(dt)
	if elapsed > 12 and course == null and flight == null and dive == null and city == null and journey == null and expedition == null:
		hint_label.text = finish_hint() + (loc("     • Checkpoint saved") if checkpoint_active else "")
	for item in pickups:
		if item.taken: continue
		item.node.position.y = item.origin.y + sin(clock * 3 + item.origin.x) * 5
		if player.position.distance_to(item.node.position) < 40:
			item.taken = true
			item.node.hide()
			coins += 5 if item.gem else 1
			if item.gem: gems_collected += 1
			sound("gem" if item.gem else "coin")
			burst(item.origin, Color("f5cf6e"))
	for enemy in enemies:
		if not enemy.alive: continue
		var s: Sprite2D = enemy.node
		s.position.x += enemy.direction * (80 + mini(level_index, 3) * 18 + maxi(0, level_index - 7) * 7) * dt
		if s.position.x < enemy.left: enemy.direction = 1.0
		if s.position.x > enemy.right: enemy.direction = -1.0
		s.flip_h = enemy.direction > 0
		s.texture = tex("Enemies", "slime_normal_walk_a" if int(clock * 7) % 2 == 0 else "slime_normal_walk_b")
		if player.hitbox().intersects(Rect2(s.position - Vector2(23, 18), Vector2(46, 42))):
			if red_time > 0:
				defeat(enemy)
			elif player.velocity.y > 60 and player.position.y < s.position.y - 16:
				defeat(enemy)
				player.velocity.y = -380
			else: hurt()
			if mode != "playing": return
	for hazard in hazards:
		if hazard.intersects(player.hitbox()): hurt()
		if mode != "playing": return
	for mover in movers:
		mover.node.position = mover.origin + Vector2(sin(clock * 1.5) * 65, 0)
	if course == null and flight == null and dive == null and city == null and journey == null and expedition == null and not checkpoint_active and absf(player.position.x - 2688) < 48 and player.position.y > 450:
		checkpoint_active = true
		checkpoint = Vector2(2688, 520)
		checkpoint_sprite.texture = tex("Tiles", "flag_green_a")
		sound("magic")
	if section_banner_time > 0:
		section_banner_time -= dt
		hint_label.text = loc("Section %d/%d") % [section_scores.size() + 1, trail_sections.size()] + "  ·  " + loc(LEVEL_NAMES[level_index])
	if player.position.x > goal_x and player.position.y > 420 and (course == null or course.can_finish()) and (flight == null or flight.landed) and (dive == null or dive.landed) and (city == null or city.arrived) and (expedition == null or expedition.complete()):
		finish_level()
	update_particles(dt)

func update_particles(dt: float) -> void:
	for particle in particles:
		particle.life -= dt
		particle.pos += particle.vel * dt
		particle.vel.y += 500 * dt
	particles = particles.filter(func(p): return p.life > 0)
	queue_redraw()

func burst(pos: Vector2, color: Color) -> void:
	for i in range(12):
		particles.append({"pos": pos, "vel": Vector2(randf_range(-140, 140), randf_range(-250, -80)), "life": 0.6, "color": color})

func _draw() -> void:
	for p in particles:
		draw_circle(p.pos, 4 * p.life / 0.6, p.color)


func reset_powers() -> void:
	powered_up = false
	blaster = false
	red_time = 0.0

func add_power(tile: int, kind: String) -> void:
	var art := {"grow": "mushroom_red", "red": "star", "blaster": "gem_blue"}
	var pos := Vector2(tile * 64 + 32, 558)
	power_items.append({"node": sprite(art[kind], pos), "kind": kind})

func defeat(enemy: Dictionary) -> void:
	if not enemy.alive: return
	enemy.alive = false
	enemies_defeated += 1
	enemy.node.hide()
	coins += 2
	sound("bump")
	burst(enemy.node.position, Color("a7cf8a"))

func update_powerups(dt: float) -> void:
	red_time = maxf(0, red_time - dt)
	shot_cooldown = maxf(0, shot_cooldown - dt)
	for i in range(power_items.size() - 1, -1, -1):
		var item := power_items[i]
		if player.position.distance_to(item.node.position) > 42: continue
		match item.kind:
			"grow": powered_up = true
			"red": red_time = 10
			"blaster": blaster = true
		item.node.queue_free()
		power_items.remove_at(i)
		sound("magic")
	if can_fire() and Input.is_action_pressed("fire") and shot_cooldown <= 0:
		shot_cooldown = 0.28
		var origin := player.position + Vector2(player.facing * 17, 0)
		shots.append({"node": sprite("fireball", origin, "Tiles", Vector2(26, 26)), "speed": player.facing * 640, "life": 1.2})
		sound("throw")
	for i in range(shots.size() - 1, -1, -1):
		var shot := shots[i]
		var origin: Vector2 = shot.node.position
		var target := origin + Vector2(shot.speed * dt, 0)
		var query := PhysicsRayQueryParameters2D.create(origin, target, 1)
		var blocked := not world.get_world_2d().direct_space_state.intersect_ray(query).is_empty()
		shot.node.position = target
		shot.life -= dt
		if not blocked:
			for enemy in enemies:
				if enemy.alive and target.distance_to(enemy.node.position) < 31:
					defeat(enemy)
					blocked = true
					break
		if not blocked and dive != null:
			blocked = dive.hit_by_shot(target)
		if blocked or shot.life <= 0:
			shot.node.queue_free()
			shots.remove_at(i)
