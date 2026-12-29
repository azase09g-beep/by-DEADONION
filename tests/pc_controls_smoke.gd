extends SceneTree

func _initialize() -> void:
	call_deferred("_run_pc_controls_test")

func _run_pc_controls_test() -> void:
	var packed := load("res://scenes/main.tscn") as PackedScene
	if packed == null:
		push_error("PC CONTROLS TEST: main scene failed to load")
		quit(1)
		return
	var game := packed.instantiate()
	root.add_child(game)
	await process_frame
	if not bool(game.call("_is_desktop_build")):
		push_error("PC CONTROLS TEST: CI desktop platform was not detected")
		quit(1)
		return
	var touch_controls := game.get("touch_controls") as Control
	var interact_button := game.get("interact_button") as Control
	var pc_hint := game.get("pc_controls_label") as Label
	if touch_controls == null or touch_controls.visible:
		push_error("PC CONTROLS TEST: Android touch overlay is visible on desktop")
		quit(1)
		return
	if interact_button == null or interact_button.visible:
		push_error("PC CONTROLS TEST: mobile interact button is visible on desktop")
		quit(1)
		return
	if pc_hint == null or not pc_hint.visible or not pc_hint.text.contains("MOUSE AIM"):
		push_error("PC CONTROLS TEST: desktop control hint is missing")
		quit(1)
		return
	var startup_panel := game.get("startup_panel") as Control
	var settings_panel := game.get("settings_panel") as Control
	var inventory_toggle := game.get("inventory_toggle_button") as Control
	var journal_panel := game.get("journal_panel") as Control
	var ability_button := game.get("ability_button") as Control
	print("PC HUD DEBUG viewport=", game.get_viewport_rect().size, " startup_position=", startup_panel.position if startup_panel != null else Vector2.ZERO, " startup_size=", startup_panel.size if startup_panel != null else Vector2.ZERO)
	if startup_panel == null or startup_panel.position.distance_to((game.get_viewport_rect().size - startup_panel.size) * 0.5) > 1.0 or startup_panel.position.x < 0.0 or startup_panel.position.y < 0.0 or startup_panel.position.x + startup_panel.size.x > game.get_viewport_rect().size.x or startup_panel.position.y + startup_panel.size.y > game.get_viewport_rect().size.y:
		push_error("PC CONTROLS TEST: startup menu is not centered in active viewport")
		quit(1)
		return
	print("PC HUD SETTINGS DEBUG viewport=", game.get_viewport_rect().size, " settings_position=", settings_panel.position if settings_panel != null else Vector2.ZERO, " settings_size=", settings_panel.size if settings_panel != null else Vector2.ZERO)
	if settings_panel == null or settings_panel.position.distance_to((game.get_viewport_rect().size - settings_panel.size) * 0.5) > 1.0 or settings_panel.position.x < 0.0 or settings_panel.position.y < 0.0 or settings_panel.position.x + settings_panel.size.x > game.get_viewport_rect().size.x or settings_panel.position.y + settings_panel.size.y > game.get_viewport_rect().size.y:
		push_error("PC CONTROLS TEST: settings panel is not centered in active viewport")
		quit(1)
		return
	if journal_panel == null or journal_panel.position.distance_to((game.get_viewport_rect().size - journal_panel.size) * 0.5) > 1.0:
		push_error("PC CONTROLS TEST: journal panel is not centered in active viewport")
		quit(1)
		return
	if inventory_toggle == null or inventory_toggle.position != Vector2(14, 42):
		push_error("PC CONTROLS TEST: inventory HUD position is incorrect")
		quit(1)
		return
	var inventory_label := game.get("inventory_label") as Label
	var message_label := game.get("message_label") as Label
	if inventory_label == null or message_label == null:
		push_error("PC CONTROLS TEST: top HUD labels are missing")
		quit(1)
		return
	if message_label.position.x < inventory_label.position.x + inventory_label.size.x + 8.0:
		push_error("PC CONTROLS TEST: interaction prompt overlaps inventory status")
		quit(1)
		return
	if message_label.position.x + message_label.size.x > game.get_viewport_rect().size.x - 126.0:
		push_error("PC CONTROLS TEST: interaction prompt overlaps right-side action rail")
		quit(1)
		return
	if ability_button == null or ability_button.position.distance_to(Vector2(game.get_viewport_rect().size.x - 114.0, 12.0)) > 1.0:
		push_error("PC CONTROLS TEST: right-side PC HUD layout is incorrect")
		quit(1)
		return
	print("PC controls: touch overlay hidden; centered menus; top HUD labels and right action rail do not overlap")
	game.queue_free()
	await process_frame
	quit(0)
