extends CharacterBody2D

const SPEED := 74.0
const JOYSTICK_CENTER := Vector2(62, 208)
const JOYSTICK_RADIUS := 34.0

var touch_vector := Vector2.ZERO
var active_touch := -1
var joystick_visible := false

func _ready() -> void:
	z_index = 5
	queue_redraw()

func _physics_process(_delta: float) -> void:
	var keyboard := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := keyboard if keyboard.length() > 0.05 else touch_vector
	velocity = direction * SPEED
	move_and_slide()
	position.x = clampf(position.x, 24.0, 456.0)
	position.y = clampf(position.y, 48.0, 248.0)
	queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and event.position.x < 190.0 and active_touch == -1:
			active_touch = event.index
			joystick_visible = true
			_update_touch_vector(event.position)
		elif not event.pressed and event.index == active_touch:
			active_touch = -1
			touch_vector = Vector2.ZERO
			joystick_visible = false
	elif event is InputEventScreenDrag and event.index == active_touch:
		_update_touch_vector(event.position)

func _update_touch_vector(screen_position: Vector2) -> void:
	var local_position := get_viewport().get_canvas_transform().affine_inverse() * screen_position
	var offset := local_position - JOYSTICK_CENTER
	touch_vector = offset.limit_length(JOYSTICK_RADIUS) / JOYSTICK_RADIUS
	queue_redraw()

func _draw() -> void:
	# Temporary crisp pixel silhouette; replaced by authored sprite animation later.
	draw_rect(Rect2(-6, -10, 12, 15), Color("#5a263f"))
	draw_rect(Rect2(-5, -15, 10, 8), Color("#d6b28b"))
	draw_rect(Rect2(-6, -17, 12, 5), Color("#241c2d"))
	draw_rect(Rect2(-8, -4, 16, 10), Color("#71304a"))
	draw_rect(Rect2(-7, 5, 5, 5), Color("#30283a"))
	draw_rect(Rect2(2, 5, 5, 5), Color("#30283a"))
	draw_rect(Rect2(7, -12, 3, 16), Color("#8d6a9a"))
	draw_rect(Rect2(6, -15, 5, 5), Color("#c8a5ed"))
	if joystick_visible:
		var joystick_local := JOYSTICK_CENTER - global_position
		draw_circle(joystick_local, JOYSTICK_RADIUS, Color(0.10, 0.08, 0.14, 0.62))
		draw_arc(joystick_local, JOYSTICK_RADIUS, 0.0, TAU, 32, Color("#9a789d"), 2.0)
		draw_circle(joystick_local + touch_vector * JOYSTICK_RADIUS, 11.0, Color("#d4b5dc"))
