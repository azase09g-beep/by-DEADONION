extends CharacterBody2D

signal moved(direction: Vector2)

const WALK_SPEED := 76.0
const FRAME_TIME := 0.16
var mobile_direction := Vector2.ZERO
var facing := Vector2.DOWN
var anim_clock := 0.0
var frame := 0

func _ready() -> void:
	z_index = 10
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	floor_snap_length = 0.0
	queue_redraw()

func _physics_process(delta: float) -> void:
	var keyboard := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := keyboard if keyboard.length_squared() > 0.01 else mobile_direction
	if direction.length_squared() > 0.01:
		facing = direction.normalized()
		anim_clock += delta
		if anim_clock >= FRAME_TIME:
			anim_clock = 0.0
			frame = (frame + 1) % 4
	else:
		anim_clock = 0.0
		frame = 0
	velocity = direction.normalized() * WALK_SPEED if direction.length_squared() > 0.01 else Vector2.ZERO
	move_and_slide()
	global_position.x = clampf(global_position.x, 24.0, 616.0)
	global_position.y = clampf(global_position.y, 62.0, 338.0)
	moved.emit(direction)
	queue_redraw()

func _draw() -> void:
	# Four-frame pixel animation: robe sway, stepping feet, face, hood and crystal staff.
	var step := frame % 2
	var bob := -1 if frame == 1 or frame == 3 else 0
	# Ground shadow
	draw_rect(Rect2(-10, 11, 20, 4), Color("#0b0911"))
	# Boots and lower robe
	draw_rect(Rect2(-7 + step, 6 + bob, 5, 5), Color("#282333"))
	draw_rect(Rect2(2 - step, 6 - bob, 5, 5), Color("#282333"))
	draw_rect(Rect2(-8, -1 + bob, 16, 12), Color("#54243f"))
	draw_rect(Rect2(-6, 1 + bob, 12, 8), Color("#71304d"))
	draw_rect(Rect2(-2, 0 + bob, 4, 9), Color("#b18459"))
	draw_rect(Rect2(-8, 7 + bob, 16, 2), Color("#30192f"))
	# Hood and face
	draw_rect(Rect2(-7, -13 + bob, 14, 13), Color("#241b31"))
	draw_rect(Rect2(-5, -15 + bob, 10, 5), Color("#38243c"))
	draw_rect(Rect2(-4, -10 + bob, 8, 8), Color("#c69a79"))
	draw_rect(Rect2(-5, -12 + bob, 10, 3), Color("#211827"))
	draw_rect(Rect2(-3, -8 + bob, 2, 2), Color("#e6c17e"))
	draw_rect(Rect2(2, -8 + bob, 2, 2), Color("#e6c17e"))
	draw_rect(Rect2(-6, -4 + bob, 12, 2), Color("#8a5260"))
	# Shoulder cape and trim
	draw_rect(Rect2(-10, -3 + bob, 4, 9), Color("#4b203a"))
	draw_rect(Rect2(6, -3 + bob, 4, 9), Color("#4b203a"))
	draw_rect(Rect2(-8, -2 + bob, 2, 7), Color("#bd8955"))
	draw_rect(Rect2(6, -2 + bob, 2, 7), Color("#bd8955"))
	# Crystal-tipped walking staff
	draw_rect(Rect2(9, -10 + bob, 2, 24), Color("#9a704d"))
	draw_rect(Rect2(8, -13 + bob, 4, 4), Color("#7e5b9e"))
	draw_rect(Rect2(9, -15 + bob, 2, 3), Color("#d5b2f0"))
	draw_rect(Rect2(8, -11 + bob, 1, 2), Color("#e8d4ff"))
