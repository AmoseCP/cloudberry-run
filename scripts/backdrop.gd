extends Node2D
var game: Node
var clock := 0.0
func _process(dt: float) -> void:
	clock += dt
	queue_redraw()
func _draw() -> void:
	var view := get_viewport_rect().size
	var sx := view.x / 1280.0
	var sy := view.y / 720.0
	draw_set_transform(Vector2.ZERO, 0, Vector2(sx, sy))
	var theme_index: int = game.level_index if game.mode != "menu" else 0
	var expert: int = theme_index - game.Levels.FIRST_EXPERT
	if theme_index >= game.Levels.FIRST_CURVES and theme_index < game.Levels.FIRST_CURVES + 5:
		draw_city(theme_index - game.Levels.FIRST_CURVES)
		return
	if theme_index >= game.Levels.FIRST_JOURNEY:
		theme_index = (theme_index - game.Levels.FIRST_JOURNEY) % 8
	if theme_index >= game.Levels.FIRST_CITY:
		draw_city(theme_index - game.Levels.FIRST_CITY)
		return
	var palettes := [0, 1, 2, 0, 3, 4, 5, 2, 3, 1, 5, 4, 2, 0, 1, 3, 5, 2, 0, 1, 3, 4, 2]
	theme_index = palettes[theme_index]
	var skies := [Color("d9efed"), Color("f8e7c4"), Color("d9dcef"), Color("dce9cb"), Color("e4f4fb"), Color("edc5b2")]
	var sky: Color = skies[theme_index]
	if expert >= 0: sky = Color("334655") if expert == 0 else Color("392b45")
	draw_rect(Rect2(0, 0, 1280, 720), sky)
	draw_circle(Vector2(1040, 160), 67, Color("b6d2e8") if expert >= 0 else Color("fff5cd"))
	draw_circle(Vector2(1040, 160), 82, Color(1, 0.96, 0.8, 0.15))
	var offset: float = game.camera_x
	for i in range(9):
		var x := fposmod(i * 230.0 - offset * 0.12 + clock * 5, 1700) - 180
		var y := 100.0 + (i % 3) * 45
		draw_style_box(cloud_box(), Rect2(x, y, 130, 24))
		draw_circle(Vector2(x + 45, y), 27, Color("f4faf5"))
		draw_circle(Vector2(x + 78, y - 5), 35, Color("f4faf5"))
	for layer in range(3):
		var colors := [Color("c1ded6"), Color("a2cbbb"), Color("78ac9b")]
		if theme_index == 1:
			colors = [Color("ecd3a2"), Color("dbb67f"), Color("c39c6e")]
		elif theme_index == 2:
			colors = [Color("c4c5df"), Color("a3abc9"), Color("8994b6")]
		elif theme_index == 3:
			colors = [Color("b8d4ae"), Color("8fb899"), Color("639281")]
		elif theme_index == 4:
			colors = [Color("d4e8f1"), Color("b9d5e4"), Color("98bdcf")]
		elif theme_index == 5:
			colors = [Color("d6a18e"), Color("b68178"), Color("895f62")]
		if expert == 0:
			colors = [Color("7e98ae"), Color("627d96"), Color("425a73")]
		elif expert == 1:
			colors = [Color("93768f"), Color("6a526e"), Color("543f5b")]
		for i in range(8):
			var x := fposmod(i * 330.0 - offset * (0.16 + layer * 0.12), 2300) - 330
			var y := 580.0 + layer * 65
			draw_circle(Vector2(x, y), 230 - layer * 25, colors[layer])
			draw_rect(Rect2(x - 230, y, 460, 300), colors[layer])
func cloud_box() -> StyleBoxFlat:
	var b := StyleBoxFlat.new()
	b.bg_color = Color("f4faf5")
	b.set_corner_radius_all(12)
	return b

func draw_city(stage: int) -> void:
	var skies := [Color("f4dfc4"), Color("d2ebf0"), Color("fcdec1"), Color("cbc6e5"), Color("253258")]
	var distant := [Color("a3a9b9"), Color("a0bacb"), Color("b2a7b8"), Color("9291b6"), Color("48537a")]
	var near := [Color("647e99"), Color("52899c"), Color("807a94"), Color("626c98"), Color("344768")]
	draw_rect(Rect2(0, 0, 1280, 720), skies[stage])
	draw_circle(Vector2(1040, 135), 56, Color("fff2c5"))
	for layer in range(2):
		var interval := 104 if layer == 0 else 156
		var scroll: float = game.camera_x * (0.19 + layer * 0.28)
		var start := floori(scroll / interval)
		for i in range(start - 1, start + 15):
			var x := i * interval - scroll
			var height := 159 + posmod(i * 137 + stage * 83 + layer * 53, 235)
			var y := 460 - height
			var width := interval - 15 - posmod(i * 13, 25)
			draw_rect(Rect2(x, y, width, height + 160), distant[stage] if layer == 0 else near[stage])
			draw_rect(Rect2(x + width * 0.23, y - 15, width * 0.54, 15), distant[stage] if layer == 0 else near[stage])
			if layer == 0: continue
			for floor_y in range(y + 17, 405, 22):
				for column in range(12, width - 10, 20):
					var window_color := Color("f3d8a3") if posmod(floor_y + column + i * 73, 7) < 3 else Color("bed2dc")
					if stage >= 3 and window_color == Color("bed2dc"): window_color = Color("8094b5")
					draw_rect(Rect2(x + column, floor_y, 9, 10), window_color)
	draw_rect(Rect2(0, 408, 1280, 203), Color("7e8f9d") if stage < 4 else Color("545e76"))
