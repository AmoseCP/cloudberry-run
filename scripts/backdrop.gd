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
	var palettes := [0, 1, 2, 0, 3, 4, 5, 2, 3, 1, 5, 4, 2]
	theme_index = palettes[theme_index]
	var skies := [Color("d9efed"), Color("f8e7c4"), Color("d9dcef"), Color("dce9cb"), Color("e4f4fb"), Color("edc5b2")]
	draw_rect(Rect2(0, 0, 1280, 720), skies[theme_index])
	draw_circle(Vector2(1040, 160), 67, Color("fff5cd"))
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
