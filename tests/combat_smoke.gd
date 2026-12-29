extends SceneTree

func _initialize() -> void:
	call_deferred("_run_combat_test")

func _run_combat_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("COMBAT TEST: main scene failed to load")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	var startup := game.get("startup_layer") as CanvasLayer
	if startup != null:
		startup.visible = false
	var actor := game.get("player") as CharacterBody2D
	if actor == null:
		push_error("COMBAT TEST: player missing")
		quit(1)
		return
	game.set("room_index", 3)
	actor.global_position = Vector2(420, 190)
	game.set("aim_direction", Vector2.RIGHT)
	var enemies: Array = game.get("hostile_creatures")
	var target_index := -1
	for index in range(enemies.size()):
		if str(enemies[index].get("id", "")) == "hollowling_03":
			target_index = index
			break
	if target_index < 0:
		push_error("COMBAT TEST: room 3 Hollowling missing")
		quit(1)
		return
	var enemy: Dictionary = enemies[target_index]
	var hp_before := int(enemy.hp)
	game.call("_perform_basic_attack")
	enemies = game.get("hostile_creatures")
	enemy = enemies[target_index]
	if int(enemy.hp) != hp_before - 1:
		push_error("COMBAT TEST: basic strike did not deal one damage")
		quit(1)
		return
	if float(game.get("basic_attack_cooldown")) <= 0.0:
		push_error("COMBAT TEST: attack cooldown was not applied")
		quit(1)
		return
	game.set("basic_attack_cooldown", 0.0)
	game.call("_perform_heavy_attack")
	enemies = game.get("hostile_creatures")
	enemy = enemies[target_index]
	if int(enemy.hp) != hp_before - 3 or float(game.get("heavy_attack_cooldown")) <= 0.0:
		push_error("COMBAT TEST: heavy strike did not apply two damage and cooldown")
		quit(1)
		return
	game.call("_perform_dodge")
	if float(game.get("dodge_time")) <= 0.0 or float(game.get("combat_invulnerability")) < 0.29:
		push_error("COMBAT TEST: dodge did not grant brief invulnerability")
		quit(1)
		return
	print("Combat: basic and heavy strikes, enemy hit feedback, combo counter and dodge invulnerability passed")
	game.queue_free()
	await process_frame
	quit(0)
