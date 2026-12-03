extends SceneTree
func _initialize() -> void:
	# Run with --main-pack <exported EXE/PCK> and an absolute --script path.
	var splash: String = ProjectSettings.get_setting("application/boot_splash/image", "")
	assert(splash == "res://assets/branding/logo.png", "Export uses wrong boot splash")
	assert(ProjectSettings.get_setting("application/config/version") == "0.10.0")
	assert(FileAccess.file_exists(splash), "Raw PNG missing from export: would show fallback")
	var raw := FileAccess.get_file_as_bytes(splash)
	var img := Image.new()
	assert(img.load_png_from_buffer(raw) == OK)
	assert(img.get_size() == Vector2i(512, 512))
	assert(FileAccess.file_exists("res://assets/branding/cloudberry.ico"))
	var font: Font = load("res://assets/fonts/cloudberry-ui.ttf")
	assert(font != null and font.has_char("莓".unicode_at(0)))
	assert(font.has_char("击".unicode_at(0)) and font.has_char("杀".unicode_at(0)))
	assert(load("res://scripts/chinese.gd").TEXT.get("Settings") == "设置")
	print("PASS: Exported pack includes decodable custom boot PNG and native ICO, version 0.10.0")
	quit()
