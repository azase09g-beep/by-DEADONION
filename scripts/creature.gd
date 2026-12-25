extends Node2D

signal discovered(species_id: String, display_name: String, field_note: String)

@export var species_id := "hush_moth"
@export var display_name := "Hush Moth"
@export_multiline var field_note := "A quiet presence that drifts around old light."
@export var behavior := "orbit"
@export var tint := Color("#b49ad4")
@export var home_position := Vector2.ZERO
@export var room_bounds := Rect2(24, 62, 592, 276)

var target: Node2D
var clock := 0.0
var wander_target := Vector2.ZERO
var discovered_once := false
var ability_state := ""
var reveal_active := false
var bob_phase := 0.0

func _ready() -> void:
	position = home_position
	wander_target = home_position + Vector2(24, 0)
	z_index = 6

func _process(delta: float) -> void:
	clock += delta
	bob_phase += delta * (1.8 if behavior == "watcher" else 3.2)
	if not is_instance_valid(target):
		queue_redraw()
		return
	var distance := global_position.distance_to(target.global_position)
	var direction := (target.global_position - global_position).normalized()
	match behavior:
		"watcher":
			if distance < 110.0:
				position -= direction * 5.0 * delta
			elif distance > 155.0:
				position += direction * 3.0 * delta
		"shy":
			if distance < 100.0:
				position -= direction * 34.0 * delta
			else:
				_wander(delta, 11.0)
		"orbit":
			var orbit := Vector2(cos(clock * 0.7), sin(clock * 0.7))
			var desired := target.global_position + orbit * 78.0
			position = position.lerp(desired, minf(delta * 0.28, 1.0))
		"echo":
			if distance > 82.0:
				position += direction * 17.0 * delta
			elif distance < 60.0:
				position -= direction * 9.0 * delta
		_:
			_wander(delta, 14.0)
	if ability_state == "ward" and distance < 125.0:
		position -= direction * 22.0 * delta
	elif ability_state == "lure" and distance > 36.0:
		position += direction * 12.0 * delta
	position.x = clampf(position.x, room_bounds.position.x, room_bounds.end.x)
	position.y = clampf(position.y, room_bounds.position.y, room_bounds.end.y)
	if not discovered_once and distance < (145.0 if reveal_active else 58.0):
		discovered_once = true
		discovered.emit(species_id, display_name, field_note)
	queue_redraw()

func _wander(delta: float, speed: float) -> void:
	if global_position.distance_to(wander_target) < 8.0 or clock >= 5.0:
		clock = 0.0
		wander_target = home_position + Vector2(randf_range(-42, 42), randf_range(-30, 30))
	position = position.move_toward(wander_target, speed * delta)

func _draw() -> void:
	var bob := sin(bob_phase) * 2.0
	var glow := Color(tint.r, tint.g, tint.b, 0.12 if not reveal_active else 0.30)
	draw_circle(Vector2(0, bob), 15.0 if reveal_active else 10.0, glow)
	match behavior:
		"watcher":
			draw_rect(Rect2(-7, -12 + bob, 14, 23), Color("#272232"))
			draw_rect(Rect2(-5, -7 + bob, 10, 8), tint)
			draw_rect(Rect2(-3, -5 + bob, 2, 3), Color("#fff0bd"))
			draw_rect(Rect2(1, -5 + bob, 2, 3), Color("#fff0bd"))
			draw_rect(Rect2(-3, 8 + bob, 2, 8), Color("#51405b"))
			draw_rect(Rect2(2, 8 + bob, 2, 8), Color("#51405b"))
		"shy":
			draw_rect(Rect2(-8, -4 + bob, 16, 11), Color("#39433b"))
			draw_rect(Rect2(-5, -9 + bob, 10, 8), tint)
			draw_rect(Rect2(-3, -6 + bob, 2, 2), Color("#e6d7a0"))
			draw_rect(Rect2(2, -6 + bob, 2, 2), Color("#e6d7a0"))
			draw_rect(Rect2(-12, 1 + bob, 5, 3), Color("#65735a"))
			draw_rect(Rect2(7, 1 + bob, 5, 3), Color("#65735a"))
		"orbit":
			draw_rect(Rect2(-3, -9 + bob, 6, 18), tint)
			draw_rect(Rect2(-9, -5 + bob, 6, 8), Color("#806ba4"))
			draw_rect(Rect2(3, -5 + bob, 6, 8), Color("#806ba4"))
			draw_rect(Rect2(-1, -12 + bob, 2, 3), Color("#e6d8a5"))
		_:
			draw_rect(Rect2(-6, -12 + bob, 12, 22), Color("#313047"))
			draw_rect(Rect2(-4, -8 + bob, 8, 6), tint)
			draw_rect(Rect2(-2, -6 + bob, 2, 2), Color("#bde3e6"))
			draw_rect(Rect2(2, -6 + bob, 2, 2), Color("#bde3e6"))
			draw_rect(Rect2(-9, 4 + bob, 4, 8), Color("#4b4566"))
			draw_rect(Rect2(5, 4 + bob, 4, 8), Color("#4b4566"))
	if reveal_active:
		draw_arc(Vector2(0, bob), 17.0, 0.0, TAU, 24, Color("#d9c2ff"), 1.0)
