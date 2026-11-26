extends SceneTree
func _initialize() -> void:
	var image := Image.new()
	assert(image.load_svg_from_string(FileAccess.get_file_as_string("res://icon.svg")) == OK)
	assert(image.save_png("res://assets/branding/logo.png") == OK)
	# Native Windows icon: every Windows shell size, no fallback Godot frames.
	var payloads: Array[PackedByteArray] = []
	var sizes := [16, 32, 48, 64, 128, 256]
	for size_ in sizes:
		var resized := image.duplicate()
		resized.resize(size_, size_, Image.INTERPOLATE_LANCZOS)
		payloads.append(resized.save_png_to_buffer())
	var file := FileAccess.open("res://assets/branding/cloudberry.ico", FileAccess.WRITE)
	file.store_16(0)
	file.store_16(1)
	file.store_16(sizes.size())
	var offset := 6 + sizes.size() * 16
	for i in range(sizes.size()):
		file.store_8(sizes[i] % 256)
		file.store_8(sizes[i] % 256)
		file.store_16(0)
		file.store_16(1)
		file.store_16(32)
		file.store_32(payloads[i].size())
		file.store_32(offset)
		offset += payloads[i].size()
	for payload in payloads: file.store_buffer(payload)
	file.close()
	quit()
