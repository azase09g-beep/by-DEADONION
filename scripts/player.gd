extends CharacterBody2D

signal moved(direction: Vector2)

const WALK_SPEED := 76.0
const FRAME_TIME := 0.14
const MageFactory = preload("res://scripts/mage_sprite_factory.gd")
var mobile_direction := Vector2.ZERO
var equipment_speed_bonus := 0.0
var ability_speed_bonus := 0.0
var facing := Vector2.DOWN
var anim_clock := 0.0
var frame := 0
var sprite: Sprite2D
var frame_textures: Array = []
var idle_clock := 0.0
var cast_time := 0.0

func _ready() -> void:
	z_index = 10
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	floor_snap_length = 0.0
	frame_textures = MageFactory.build_frames()
	sprite = Sprite2D.new()
	sprite.name = "MageSprite"
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.position = Vector2(0, -5)
	sprite.scale = Vector2(0.85, 0.85)
	add_child(sprite)
	_update_sprite()

func play_cast() -> void:
	cast_time = 0.42
	anim_clock = 0.0
	frame = 1
	_update_sprite()

func _physics_process(delta: float) -> void:
	var keyboard := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := keyboard if keyboard.length_squared() > 0.01 else mobile_direction
	cast_time = maxf(0.0, cast_time - delta)
	if direction.length_squared() > 0.01:
		facing = direction.normalized()
		anim_clock += delta
		if anim_clock >= FRAME_TIME:
			anim_clock = 0.0
			frame = (frame + 1) % 4
		idle_clock = 0.0
	else:
		anim_clock = 0.0
		idle_clock += delta
		if cast_time <= 0.0:
			frame = 0
	velocity = direction.normalized() * WALK_SPEED * (1.0 + equipment_speed_bonus + ability_speed_bonus) if direction.length_squared() > 0.01 else Vector2.ZERO
	move_and_slide()
	global_position.x = clampf(global_position.x, 24.0, 616.0)
	global_position.y = clampf(global_position.y, 62.0, 338.0)
	_update_sprite()
	moved.emit(direction)

func _update_sprite() -> void:
	if not is_instance_valid(sprite) or frame_textures.is_empty():
		return
	var row := 0
	if absf(facing.x) > absf(facing.y):
		row = 1 if facing.x < 0.0 else 2
	elif facing.y < -0.2:
		row = 3
	sprite.texture = frame_textures[row][frame]
	var idle_bob := sin(idle_clock * 2.8) * 0.7 if velocity.length_squared() <= 0.01 else 0.0
	sprite.position = Vector2(0, -5 + idle_bob)
	var cast_strength := clampf(cast_time / 0.42, 0.0, 1.0)
	sprite.scale = Vector2(0.85, 0.85) * (1.0 + cast_strength * 0.055)
	sprite.rotation = -0.08 * cast_strength if row == 1 else (0.08 * cast_strength if row == 2 else 0.0)
	sprite.modulate = Color(1.0, 0.88 + cast_strength * 0.12, 1.0, 1.0)
