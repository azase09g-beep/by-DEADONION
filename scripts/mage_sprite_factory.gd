extends RefCounted
class_name MageSpriteFactory

const DIRECTIONS := ["down", "left", "right", "up"]
const FRAME_COUNT := 4

static func build_frames() -> Array:
	var result: Array = []
	for direction in DIRECTIONS:
		var row: Array = []
		for frame_index in range(FRAME_COUNT):
			var path := "res://assets/sprites/mage/%s_%02d.png" % [direction, frame_index]
			var texture := load(path) as Texture2D
			if texture == null:
				push_error("Missing mage animation frame: " + path)
				return []
			row.append(texture)
		result.append(row)
	return result
