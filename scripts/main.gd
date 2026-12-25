extends Node2D

const ROOM_SIZE := Vector2(640, 360)
const TILE := 16
const InventoryScript = preload("res://scripts/inventory.gd")
const PICKUPS := [
	{"id": "sealed_relic", "room": 0, "position": Vector2(470, 220), "color": "#9d79c4"},
	{"id": "ash_coin", "room": 0, "position": Vector2(150, 270), "color": "#d18a53"},
	{"id": "moon_shard", "room": 1, "position": Vector2(470, 220), "color": "#9cc9df"},
	{"id": "root_key", "room": 1, "position": Vector2(170, 150), "color": "#8c9a62"},
	{"id": "old_charm", "room": 1, "position": Vector2(500, 290), "color": "#b77b91"}
]
var player: CharacterBody2D
var room_index := 0
var altar_used := false
var inventory_manager
var message_label: Label
var inventory_label: Label
var interact_button: Button
var inventory_toggle_button: Button
var inventory_panel: PanelContainer
var inventory_description: Label
var inventory_slot_buttons: Array[Button] = []

func _ready() -> void:
	inventory_manager = InventoryScript.new()
	inventory_manager.load_game()
	room_index = inventory_manager.room_index
	altar_used = inventory_manager.altar_used
	_build_player()
	_build_camera()
	_build_hud()
	_update_inventory_ui()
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
	inventory_toggle_button = Button.new()
	inventory_toggle_button.text = "I  ·  BAG"
	inventory_toggle_button.position = Vector2(12, 38)
	inventory_toggle_button.size = Vector2(86, 28)
	inventory_toggle_button.add_theme_stylebox_override("normal", _button_style(Color("#35263f")))
	inventory_toggle_button.pressed.connect(_toggle_inventory)
	hud.add_child(inventory_toggle_button)
	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(12, 70)
	inventory_panel.size = Vector2(190, 232)
	inventory_panel.visible = false
	inventory_panel.add_theme_stylebox_override("panel", _button_style(Color("#17121f")))
	hud.add_child(inventory_panel)
	var inventory_box := VBoxContainer.new()
	inventory_box.add_theme_constant_override("separation", 3)
	inventory_panel.add_child(inventory_box)
	var title := Label.new()
	title.text = "SATCHEL  ·  6 SLOTS"
	title.add_theme_color_override("font_color", Color("#d8b9dc"))
	inventory_box.add_child(title)
	for slot_index in range(InventoryScript.MAX_SLOTS):
		var slot_button := Button.new()
		slot_button.custom_minimum_size = Vector2(166, 23)
		slot_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		slot_button.add_theme_font_size_override("font_size", 12)
		slot_button.add_theme_stylebox_override("normal", _button_style(Color("#282033")))
		slot_button.pressed.connect(_select_inventory_slot.bind(slot_index))
		inventory_box.add_child(slot_button)
		inventory_slot_buttons.append(slot_button)
	inventory_description = Label.new()
	inventory_description.custom_minimum_size = Vector2(166, 48)
	inventory_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_description.add_theme_font_size_override("font_size", 11)
	inventory_description.add_theme_color_override("font_color", Color("#d5c4d5"))
	inventory_box.add_child(inventory_description)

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
	if Input.is_action_just_pressed("inventory_toggle"):
		_toggle_inventory()
	inventory_label.text = "ITEMS: %d/%d" % [inventory_manager.items.size(), InventoryScript.MAX_SLOTS]
	var nearby := _get_nearby_pickup()
	var altar_distance := player.global_position.distance_to(Vector2(320, 220))
	var gate_distance := player.global_position.distance_to(Vector2(320, 65))
	if not nearby.is_empty():
		message_label.text = "E / TAP — Pick up " + inventory_manager.item_name(str(nearby.id))
		interact_button.visible = true
	elif room_index == 0 and altar_distance < 54.0 and not altar_used:
		message_label.text = "E / TAP — Examine the forgotten altar"
		interact_button.visible = true
	elif gate_distance < 58.0:
		message_label.text = "E / TAP — Enter the archway"
		interact_button.visible = true
	else:
		message_label.text = "THE HOLLOW SANCTUM" if room_index == 0 else "THE ROOTBOUND VESTIBULE"
		interact_button.visible = false

func _get_nearby_pickup() -> Dictionary:
	for pickup in PICKUPS:
		if int(pickup.room) != room_index or inventory_manager.has_item(str(pickup.id)):
			continue
		if player.global_position.distance_to(pickup.position) < 42.0:
			return pickup
	return {}

func _try_interact() -> void:
	var pickup := _get_nearby_pickup()
	if not pickup.is_empty():
		var item_id := str(pickup.id)
		if inventory_manager.add_item(item_id):
			message_label.text = "Added: " + inventory_manager.item_name(item_id)
			_update_inventory_ui()
			queue_redraw()
		else:
			message_label.text = "Your satchel is full."
		return
	if room_index == 0 and player.global_position.distance_to(Vector2(320, 220)) < 54.0 and not altar_used:
		altar_used = true
		inventory_manager.altar_used = true
		inventory_manager.save_game()
		message_label.text = "The runes awaken. A quiet pulse answers."
		queue_redraw()
	elif player.global_position.distance_to(Vector2(320, 65)) < 58.0:
		_change_room()

func _change_room() -> void:
	room_index = 1 - room_index
	player.global_position = Vector2(320, 300) if room_index == 1 else Vector2(320, 82)
	player.velocity = Vector2.ZERO
	inventory_manager.room_index = room_index
	inventory_manager.save_game()
	queue_redraw()

func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	if inventory_panel.visible:
		_update_inventory_ui()

func _select_inventory_slot(slot_index: int) -> void:
	inventory_manager.selected_slot = slot_index
	inventory_manager.save_game()
	_update_inventory_ui()

func _update_inventory_ui() -> void:
	if not is_instance_valid(inventory_panel):
		return
	for index in range(inventory_slot_buttons.size()):
		var button := inventory_slot_buttons[index]
		if index < inventory_manager.items.size():
			var item_id: String = inventory_manager.items[index]
			button.text = "%d. %s" % [index + 1, inventory_manager.item_name(item_id)]
			button.disabled = false
		else:
			button.text = "%d. — Empty —" % (index + 1)
			button.disabled = true
	var selected_id := inventory_manager.selected_item_id()
	if selected_id.is_empty():
		inventory_description.text = "Select an item to read its description."
	else:
		inventory_description.text = inventory_manager.item_description(selected_id)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(inventory_manager):
		inventory_manager.room_index = room_index
		inventory_manager.altar_used = altar_used
		inventory_manager.save_game()

func _draw() -> void:
	_draw_floor()
	_draw_back_wall()
	_draw_archway()
	_draw_pillars_and_roots()
	_draw_props()
	_draw_runes()
	_draw_pickups()
	if room_index == 1:
		_draw_second_room()


func _draw_pickups() -> void:
	for pickup in PICKUPS:
		if int(pickup.room) != room_index or inventory_manager.has_item(str(pickup.id)):
			continue
		var point: Vector2 = pickup.position
		var tint := Color(str(pickup.color))
		draw_rect(Rect2(point.x - 6, point.y - 4, 12, 9), Color("#30243b"))
		draw_rect(Rect2(point.x - 4, point.y - 6, 8, 9), tint)
		draw_rect(Rect2(point.x - 2, point.y - 8, 4, 2), Color("#e7d7a5"))
		draw_rect(Rect2(point.x - 2, point.y + 2, 4, 2), Color("#4b354f"))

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
