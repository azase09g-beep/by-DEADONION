extends SceneTree

func _initialize() -> void:
	call_deferred("_run_transition_test")

func _run_transition_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("ROOM TRANSITION TEST: main scene failed to load")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	var actor := game.get("player") as CharacterBody2D
	if actor == null:
		push_error("ROOM TRANSITION TEST: player was not created")
		quit(1)
		return
	var visit_order: Array[int] = []
	for room_id in range(22):
		visit_order.append(room_id)
	for room_id in range(20, -1, -1):
		visit_order.append(room_id)
	for target_room in visit_order:
		game.call("_change_room", target_room)
		await process_frame
		if int(game.get("room_index")) != target_room:
			push_error("ROOM TRANSITION TEST: wrong room after transition to %d" % target_room)
			quit(1)
			return
		if not actor.global_position.is_finite():
			push_error("ROOM TRANSITION TEST: non-finite player position in room %d" % target_room)
			quit(1)
			return
		if actor.global_position.x < 0.0 or actor.global_position.x > 640.0 or actor.global_position.y < 0.0 or actor.global_position.y > 360.0:
			push_error("ROOM TRANSITION TEST: player spawn outside logical viewport in room %d" % target_room)
			quit(1)
			return
		if actor.velocity != Vector2.ZERO:
			push_error("ROOM TRANSITION TEST: velocity was not reset in room %d" % target_room)
			quit(1)
			return
		var stable_position := actor.global_position
		for frame_index in range(3):
			await process_frame
		if actor.global_position != stable_position:
			push_error("ROOM TRANSITION TEST: visual idle changed player coordinates in room %d" % target_room)
			quit(1)
			return
	print("Room transitions: 22/22 forward and 21/21 reverse")
	print("Player spawn: finite and inside 640x360 in every visited room")
	print("Player motion: velocity reset and idle coordinates stable")
	game.queue_free()
	await process_frame
	quit(0)
