extends Node2D

const ROOM_SIZE := Vector2(640, 360)
const TILE := 16
var player: CharacterBody2D
var room_index := 0
var altar_used := false
var key_collected := false
var message_label: Label
var inventory_label: Label
var interact_button: Button

func _ready() -> void:
	_build_player()
	_build_camera()
	_build_hud()
	queue_redraw()

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.name = "Wanderer"
	player.position = Vector2(ROOM_SIZE.x * 0.5, ROOM_SIZE.y * 0.62)
	add_child(player)
	var body_shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 7.0
	capsule.height = 22.0
	body_shape.shape = capsule
	player.add_child(body_shape)

func _build_camera() -> void:
	var camera := Camera2D.new()
	camera.name = "FollowCamera"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(ROOM_SIZE.x)
	camera.limit_bottom = int(ROOM_SIZE.y)
	camera.limit_smoothed = true
	player.add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var hud := Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	message_label = Label.new()
	message_label.position = Vector2(110, 10)
	message_label.size = Vector2(370, 28)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", Color("#e4c9dc"))
	message_label.add_theme_color_override("font_shadow_color", Color("#100b18"))
	message_label.add_theme_constant_override("shadow_offset_x", 2)
	message_label.add_theme_constant_override("shadow_offset_y", 2)
	hud.add_child(message_label)
	inventory_label = Label.new()
	inventory_label.position = Vector2(12, 12)
	inventory_label.size = Vector2(125, 24)
	inventory_label.add_theme_color_override("font_color", Color("#e5c88d"))
	hud.add_child(inventory_label)
	interact_button = Button.new()
	interact_button.text = "E"
	interact_button.size = Vector2(58, 58)
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.position = Vector2(-82, -82)
	interact_button.add_theme_color_override("font_color", Color("#f0d8f0"))
	interact_button.add_theme_stylebox_override("normal", _button_style(Color("#35263f")))
	interact_button.add_theme_stylebox_override("pressed", _button_style(Color("#78528a")))
	interact_button.pressed.connect(_try_interact)
	hud.add_child(interact_button)
	var touch_ui := Control.new()
	touch_ui.set_script(load("res://scripts/touch_controls.gd"))
	touch_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(touch_ui)
	touch_ui.set("player_path", NodePath("../../../Wanderer"))

func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#a47aa7")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	return style

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	inventory_label.text = "RELIC: %s" % ("1/1" if key_collected else "0/1")
	var altar_distance := player.global_position.distance_to(Vector2(320, 220))
	var key_distance := player.global_position.distance_to(Vector2(470, 220))
	var gate_distance := player.global_position.distance_to(Vector2(320, 65))
	if room_index == 0 and altar_distance < 54.0 and not altar_used:
		message_label.text = "E / TAP — Examine the forgotten altar"
		interact_button.visible = true
	elif room_index == 0 and key_distance < 42.0 and not key_collected:
		message_label.text = "E / TAP — Pick up the sealed relic"
		interact_button.visible = true
	elif gate_distance < 58.0:
		message_label.text = "E / TAP — Enter the archway"
		interact_button.visible = true
	else:
		message_label.text = "THE HOLLOW SANCTUM" if room_index == 0 else "THE ROOTBOUND VESTIBULE"
		interact_button.visible = false

func _try_interact() -> void:
	if room_index == 0 and player.global_position.distance_to(Vector2(470, 220)) < 42.0 and not key_collected:
		key_collected = true
		message_label.text = "Relic acquired. Its seal is warm."
		queue_redraw()
	elif room_index == 0 and player.global_position.distance_to(Vector2(320, 220)) < 54.0 and not altar_used:
		altar_used = true
		message_label.text = "The runes awaken. A quiet pulse answers."
		queue_redraw()
	elif player.global_position.distance_to(Vector2(320, 65)) < 58.0:
		_change_room()

func _change_room() -> void:
	room_index = 1 - room_index
	player.global_position = Vector2(320, 300) if room_index == 1 else Vector2(320, 82)
	player.velocity = Vector2.ZERO
	altar_used = false
	queue_redraw()

func _draw() -> void:
	_draw_floor()
	_draw_back_wall()
	_draw_archway()
	_draw_pillars_and_roots()
	_draw_props()
	_draw_runes()
	if room_index == 1:
		_draw_second_room()
	elif not key_collected:
		_draw_relic_pickup()

func _draw_relic_pickup() -> void:
	draw_rect(Rect2(464, 216, 12, 12), Color("#35243e"))
	draw_rect(Rect2(467, 213, 6, 3), Color("#b88c5c"))
	draw_rect(Rect2(467, 219, 6, 6), Color("#8c6aab"))
	draw_rect(Rect2(469, 220, 2, 4), Color("#e4c98b"))
	draw_rect(Rect2(468, 211, 4, 2), Color("#d7b6ef"))

func _draw_floor() -> void:
	draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color("#100d18"))
	for y in range(48, 360, TILE):
		for x in range(0, 640, TILE):
			var index := (x / TILE + y / TILE + room_index) % 3
			var base := [Color("#292337"), Color("#252033"), Color("#30283a")][index]
			draw_rect(Rect2(x, y, 15, 15), base)
			if (x * 7 + y * 3) % 13 == 0:
				draw_rect(Rect2(x + 3, y + 4, 2, 2), Color("#494052"))
			if (x + y) % 127 == 0:
				draw_rect(Rect2(x + 7, y + 9, 4, 1), Color("#6d5260"))

func _draw_back_wall() -> void:
	draw_rect(Rect2(0, 0, 640, 48), Color("#100d18"))
	for x in range(0, 640, 32):
		draw_rect(Rect2(x, 0, 30, 43), Color("#342a3c"))
		draw_rect(Rect2(x + 3, 3, 24, 4), Color("#514052"))
		draw_rect(Rect2(x + 4, 9, 22, 2), Color("#241e2e"))
		draw_rect(Rect2(x, 40, 30, 8), Color("#1a1523"))
	draw_rect(Rect2(0, 48, 16, 312), Color("#191522"))
	draw_rect(Rect2(624, 48, 16, 312), Color("#191522"))
	for x in [54, 180, 460, 570]:
		draw_rect(Rect2(x, 18, 2, 13), Color("#766176"))
		draw_rect(Rect2(x - 3, 28, 4, 2), Color("#766176"))

func _draw_archway() -> void:
	draw_rect(Rect2(280, 0, 80, 48), Color("#08070d"))
	draw_rect(Rect2(272, 0, 8, 48), Color("#6a4b68"))
	draw_rect(Rect2(360, 0, 8, 48), Color("#6a4b68"))
	draw_rect(Rect2(280, 0, 80, 7), Color("#765a75"))
	draw_rect(Rect2(288, 8, 64, 40), Color("#181321"))
	draw_rect(Rect2(298, 15, 44, 33), Color("#0c0a12"))
	draw_rect(Rect2(317, 18, 6, 25), Color("#49324f"))
	draw_rect(Rect2(319, 20, 2, 20), Color("#9270a3"))

func _draw_pillars_and_roots() -> void:
	for x in [48, 176, 448, 576]:
		draw_rect(Rect2(x, 48, 20, 50), Color("#3b3042"))
		draw_rect(Rect2(x - 4, 48, 28, 7), Color("#6b526b"))
		draw_rect(Rect2(x + 3, 55, 4, 36), Color("#514052"))
		draw_rect(Rect2(x - 4, 94, 28, 6), Color("#211a2b"))
	for x in [96, 112, 528, 544]:
		draw_rect(Rect2(x, 48, 3, 30), Color("#51403f"))
		draw_rect(Rect2(x - 5, 72, 8, 3), Color("#51403f"))
		draw_rect(Rect2(x + 2, 82, 8, 3), Color("#51403f"))

func _draw_props() -> void:
	if room_index == 0:
		draw_rect(Rect2(286, 210, 68, 22), Color("#393044"))
		draw_rect(Rect2(280, 205, 80, 7), Color("#6a5368"))
		draw_rect(Rect2(296, 232, 8, 24), Color("#211a2a"))
		draw_rect(Rect2(336, 232, 8, 24), Color("#211a2a"))
	else:
		draw_rect(Rect2(110, 230, 100, 12), Color("#41334a"))
		draw_rect(Rect2(116, 220, 88, 10), Color("#66506b"))
		draw_rect(Rect2(124, 210, 72, 10), Color("#31263a"))
	for point in [Vector2(88, 154), Vector2(536, 166)]:
		draw_rect(Rect2(point.x - 4, point.y, 8, 15), Color("#4b3944"))
		draw_rect(Rect2(point.x - 2, point.y - 5, 4, 7), Color("#e59b58"))
		draw_rect(Rect2(point.x - 1, point.y - 4, 2, 4), Color("#ffe0a0"))
	for point in [Vector2(150, 278), Vector2(470, 286), Vector2(210, 118)]:
		draw_rect(Rect2(point.x, point.y, 9, 4), Color("#54485c"))
		draw_rect(Rect2(point.x + 4, point.y - 3, 5, 3), Color("#393044"))

func _draw_runes() -> void:
	for point in [Vector2(128, 218), Vector2(512, 226)]:
		draw_rect(Rect2(point.x, point.y, 16, 2), Color("#684b77"))
		draw_rect(Rect2(point.x + 7, point.y - 6, 2, 14), Color("#684b77"))
		draw_rect(Rect2(point.x + 3, point.y - 3, 10, 2), Color("#a17cba"))

func _draw_second_room() -> void:
	for x in [72, 520]:
		draw_rect(Rect2(x, 112, 32, 96), Color("#30263a"))
		draw_rect(Rect2(x - 5, 112, 42, 8), Color("#6a526b"))
		draw_rect(Rect2(x + 6, 122, 5, 72), Color("#4b3b50"))
	for x in range(180, 460, 32):
		draw_rect(Rect2(x, 300, 20, 4), Color("#4b3944"))
		draw_rect(Rect2(x + 6, 294, 3, 8), Color("#604b5b"))
