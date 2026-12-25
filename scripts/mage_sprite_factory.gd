extends RefCounted
class_name MageSpriteFactory

const DIRECTIONS := ["down", "left", "right", "up"]
const FRAME_COUNT := 4
const W := 24
const H := 32

static func build_frames() -> Array:
	var result: Array = []
	var base_dir := "user://mage_frames"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(base_dir))
	for direction_index in range(4):
		var row: Array = []
		for frame_index in range(FRAME_COUNT):
			var image := _make_frame(direction_index, frame_index)
			var path := "%s/%s_%02d.png" % [base_dir, DIRECTIONS[direction_index], frame_index]
			var error := image.save_png(path)
			if error != OK:
				push_warning("Could not save mage frame: " + path)
			row.append(ImageTexture.create_from_image(image))
		result.append(row)
	return result

static func _make_frame(direction: int, frame: int) -> Image:
	var image := Image.create(W, H, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var bob := 1 if frame == 1 else (-1 if frame == 3 else 0)
	var stride := 1 if frame == 1 else (-1 if frame == 3 else 0)
	_rect(image, 7, 26 + bob, 5, 4, "#282333")
	_rect(image, 14, 26 - bob, 5, 4, "#282333")
	_rect(image, 6, 24, 13, 3, "#3c1c35")
	_rect(image, 5, 17 + bob, 14, 9, "#57243f")
	_rect(image, 7, 16 + bob, 10, 9, "#793452")
	_rect(image, 9, 17 + bob, 6, 9, "#a65b69")
	_rect(image, 10, 24, 3, 2, "#c18a63")
	_rect(image, 8, 5 + bob, 10, 12, "#241b31")
	_rect(image, 6, 7 + bob, 14, 8, "#33213c")
	_rect(image, 8, 3 + bob, 10, 5, "#4a2c4c")
	_rect(image, 9, 8 + bob, 7, 8, "#c69a79")
	_rect(image, 8, 7 + bob, 10, 3, "#211827")
	_rect(image, 10, 11 + bob, 2, 2, "#e6c17e")
	_rect(image, 14, 11 + bob, 2, 2, "#e6c17e")
	_rect(image, 7, 18 + bob, 2, 5, "#c18a63")
	_rect(image, 17, 18 - bob, 2, 5, "#c18a63")
	# Staff, crystal and small gold details.
	_rect(image, 20, 10, 2, 18, "#9a704d")
	_rect(image, 19, 7, 4, 4, "#7e5b9e")
	_rect(image, 20, 5, 2, 3, "#e0c5f4")
	_rect(image, 9, 22, 7, 1, "#d0a16b")
	if direction == 1:
		image = _mirror(image)
	elif direction == 2:
		image = _mirror(image)
	# Rear view hides the face and eyes with a continuous hood.
	if direction == 3:
		_rect(image, 8, 8 + bob, 8, 8, "#241b31")
		_rect(image, 7, 5 + bob, 10, 5, "#4a2c4c")
		_rect(image, 8, 13 + bob, 10, 4, "#57243f")
	# Side profiles use a smaller visible face and a projecting hood.
	if direction == 1 or direction == 2:
		_rect(image, 9, 9 + bob, 7, 7, "#c69a79")
		_rect(image, 7, 7 + bob, 9, 4, "#241b31")
		_rect(image, 7, 5 + bob, 10, 4, "#4a2c4c")
		_rect(image, 14, 12 + bob, 2, 2, "#e6c17e")
	# Four walking poses differ in robe hem and foot placement.
	if stride != 0:
		_rect(image, 6, 24 + stride, 5, 2, "#4b203a")
		_rect(image, 14, 24 - stride, 5, 2, "#4b203a")
	return image

static func _rect(image: Image, x: int, y: int, width: int, height: int, color_value: String) -> void:
	var color := Color(color_value)
	for py in range(maxi(0, y), mini(H, y + height)):
		for px in range(maxi(0, x), mini(W, x + width)):
			image.set_pixel(px, py, color)

static func _mirror(source: Image) -> Image:
	var target := Image.create(W, H, false, Image.FORMAT_RGBA8)
	for y in range(H):
		for x in range(W):
			target.set_pixel(W - 1 - x, y, source.get_pixel(x, y))
	return target
