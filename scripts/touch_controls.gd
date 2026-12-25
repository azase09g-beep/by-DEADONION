extends Control

@export var player_path: NodePath
const RADIUS := 34.0
const BASE_MARGIN := Vector2(76.0, 76.0)
var player: CharacterBody2D
var active_index := -1
var joystick_origin := Vector2.ZERO
var knob_position := Vector2.ZERO
var joystick_active := false
var interact_pressed := false

func _ready() -> void:
	set_process_input(true)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	call_deferred("_resolve_player")

func _resolve_player() -> void:
	if not player_path.is_empty():
		player = get_node_or_null(player_path) as CharacterBody2D

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.position.x > size.x * 0.72 and event.position.y > size.y * 0.72:
		if event.pressed and not interact_pressed:
			interact_pressed = true
			Input.action_press("interact")
		elif not event.pressed and interact_pressed:
			interact_pressed = false
			Input.action_release("interact")
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenTouch:
		var point := _to_local_screen(event.position)
		if event.pressed and active_index == -1 and point.x < size.x * 0.42:
			active_index = event.index
			joystick_active = true
			joystick_origin = Vector2(maxf(BASE_MARGIN.x, point.x), size.y - BASE_MARGIN.y)
			_update_stick(point)
			get_viewport().set_input_as_handled()
		elif not event.pressed and event.index == active_index:
			active_index = -1
			joystick_active = false
			if is_instance_valid(player):
				player.mobile_direction = Vector2.ZERO
			queue_redraw()
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and event.index == active_index:
		_update_stick(_to_local_screen(event.position))
		get_viewport().set_input_as_handled()

func _to_local_screen(point: Vector2) -> Vector2:
	return get_global_transform_with_canvas().affine_inverse() * point

func _update_stick(point: Vector2) -> void:
	var offset := (point - joystick_origin).limit_length(RADIUS)
	knob_position = joystick_origin + offset
	if is_instance_valid(player):
		player.mobile_direction = offset / RADIUS
	queue_redraw()

func _draw() -> void:
	var action_center := Vector2(size.x - 58.0, size.y - 76.0)
	draw_circle(action_center, 30.0, Color(0.20, 0.12, 0.25, 0.62))
	draw_arc(action_center, 27.0, 0.0, TAU, 32, Color(0.72, 0.55, 0.75, 0.82), 2.0)
	draw_string(ThemeDB.fallback_font, action_center + Vector2(-6, 6), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f0d8f0"))
	var center := joystick_origin if joystick_active else Vector2(BASE_MARGIN.x, size.y - BASE_MARGIN.y)
	var alpha := 0.68 if joystick_active else 0.30
	draw_circle(center, RADIUS + 4.0, Color(0.07, 0.05, 0.10, alpha))
	draw_arc(center, RADIUS, 0.0, TAU, 32, Color(0.66, 0.50, 0.69, alpha + 0.12), 2.0)
	var knob := knob_position if joystick_active else center
	draw_circle(knob, 12.0, Color(0.80, 0.68, 0.82, alpha + 0.12))
	draw_rect(Rect2(center.x - 2, center.y - 9, 4, 18), Color(0.37, 0.27, 0.42, alpha))
	draw_rect(Rect2(center.x - 9, center.y - 2, 18, 4), Color(0.37, 0.27, 0.42, alpha))
