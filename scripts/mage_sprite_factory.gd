extends RefCounted
class_name MageSpriteFactory

const DIRECTIONS := ["down", "left", "right", "up"]
const FRAME_COUNT := 4
const CHARACTER_ATLAS_PATH := "res://assets/sprites/deadonion_character_atlas.png"

static func build_frames() -> Array:
	var atlas := load(CHARACTER_ATLAS_PATH) as Texture2D
	if atlas == null:
		push_error("Missing DEADONION character atlas: " + CHARACTER_ATLAS_PATH)
		return []
	var result: Array = []
	for direction_index in range(DIRECTIONS.size()):
		var row: Array = []
		for frame_index in range(FRAME_COUNT):
			var frame_texture := AtlasTexture.new()
			frame_texture.atlas = atlas
			frame_texture.region = Rect2(frame_index * 32, direction_index * 40, 32, 40)
			row.append(frame_texture)
		result.append(row)
	return result
