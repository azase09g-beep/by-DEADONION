extends Node2D

const ROOM_SIZE := Vector2(480, 270)
const TILE := 16

var player: CharacterBody2D

func _ready() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.position = Vector2(ROOM_SIZE.x * 0.5, ROOM_SIZE.y * 0.62)
	player.name = "Wanderer"
	add_child(player)

func _draw() -> void:
	_draw_room()
	_draw_lanterns()
	_draw_archway()

func _draw_room() -> void:
	# Base stone floor, deliberately drawn on a 16 px grid.
	draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color("#171321"))
	for y in range(32, 270, TILE):
		for x in range(0, 480, TILE):
			var shade := ((x / TILE + y / TILE) % 2) == 0
			var color := Color("#292337") if shade else Color("#252033")
			draw_rect(Rect2(x, y, TILE - 1, TILE - 1), color)
			if (x * 3 + y * 5) % 11 == 0:
				draw_rect(Rect2(x + 4, y + 5, 2, 2), Color("#393149"))

	# Upper wall and side pillars.
	draw_rect(Rect2(0, 0, 480, 32), Color("#100e19"))
	for x in range(0, 480, 32):
		draw_rect(Rect2(x, 0, 30, 28), Color("#30283a"))
		draw_rect(Rect2(x + 2, 2, 26, 3), Color("#45384b"))
		draw_rect(Rect2(x, 27, 30, 5), Color("#171321"))
	draw_rect(Rect2(0, 32, 12, 238), Color("#171321"))
	draw_rect(Rect2(468, 32, 12, 238), Color("#171321"))

func _draw_lanterns() -> void:
	for point in [Vector2(72, 48), Vector2(408, 48)]:
		draw_rect(Rect2(point.x - 5, point.y - 4, 10, 15), Color("#4c3540"))
		draw_rect(Rect2(point.x - 2, point.y - 2, 4, 8), Color("#f2a65a"))
		draw_rect(Rect2(point.x - 1, point.y, 2, 4), Color("#ffe1a0"))

func _draw_archway() -> void:
	# A sealed-looking doorway hints at the next room.
	draw_rect(Rect2(216, 0, 48, 32), Color("#0b0a12"))
	draw_rect(Rect2(212, 0, 4, 32), Color("#59445a"))
	draw_rect(Rect2(264, 0, 4, 32), Color("#59445a"))
	draw_rect(Rect2(216, 0, 48, 4), Color("#59445a"))
