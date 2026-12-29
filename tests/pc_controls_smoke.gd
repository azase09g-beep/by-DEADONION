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
	var attack_button := game.get("basic_attack_button") as Control
	if attack_button == null or attack_button.visible:
		push_error("PC CONTROLS TEST: Android attack button is visible on desktop")
		quit(1)
		return
	if interact_button == null or interact_button.visible:
		push_error("PC CONTROLS TEST: mobile interact button is visible on desktop")
		quit(1)
		return
	if pc_hint == null or not pc_hint.visible or not pc_hint.text.contains("MOUSE AIM") or not pc_hint.text.contains("F ATTACK") and pc_hint.text.contains("G HEAVY") and pc_hint.text.contains("C DODGE"):
		push_error("PC CONTROLS TEST: desktop control hint is missing")
		quit(1)
		return
	var startup_panel := game.get("startup_panel") as Control
	var settings_panel := game.get("settings_panel") as Control
	var inventory_toggle := game.get("inventory_toggle_button") as Control
	var inventory_panel := game.get("inventory_panel") as Control
	var journal_panel := game.get("journal_panel") as Control
	var ability_button := game.get("ability_button") as Control
	if startup_panel == null or startup_panel.position.distance_to((game.get_viewport_rect().size - startup_panel.size) * 0.5) > 1.0 or startup_panel.position.x < 0.0 or startup_panel.position.y < 0.0 or startup_panel.position.x + startup_panel.size.x > game.get_viewport_rect().size.x or startup_panel.position.y + startup_panel.size.y > game.get_viewport_rect().size.y:
		push_error("PC CONTROLS TEST: startup menu is not centered in active viewport")
		quit(1)
		return
	if settings_panel == null or settings_panel.position.distance_to((game.get_viewport_rect().size - settings_panel.size) * 0.5) > 1.0 or settings_panel.position.x < 0.0 or settings_panel.position.y < 0.0 or settings_panel.position.x + settings_panel.size.x > game.get_viewport_rect().size.x or settings_panel.position.y + settings_panel.size.y > game.get_viewport_rect().size.y:
		push_error("PC CONTROLS TEST: settings panel is not centered in active viewport")
		quit(1)
		return
	if journal_panel == null or journal_panel.position.distance_to((game.get_viewport_rect().size - journal_panel.size) * 0.5) > 1.0:
		push_error("PC CONTROLS TEST: journal panel is not centered in active viewport")
		quit(1)
		return
	var viewport_size: Vector2 = game.get_viewport_rect().size
	if inventory_panel == null or inventory_panel.position.x < 0.0 or inventory_panel.position.y < 0.0 or inventory_panel.position.x + inventory_panel.size.x > viewport_size.x or inventory_panel.position.y + inventory_panel.size.y > viewport_size.y:
		push_error("PC CONTROLS TEST: inventory panel exceeds active viewport")
		quit(1)
		return
	if journal_panel.position.x < 0.0 or journal_panel.position.y < 0.0 or journal_panel.position.x + journal_panel.size.x > viewport_size.x or journal_panel.position.y + journal_panel.size.y > viewport_size.y:
		push_error("PC CONTROLS TEST: journal panel exceeds active viewport")
		quit(1)
		return
	var inventory_scroll := inventory_panel.get_node_or_null("InventoryPanelScroll") as ScrollContainer
	var journal_panel_scroll := journal_panel.get_node_or_null("JournalPanelScroll") as ScrollContainer
	if inventory_scroll == null or inventory_scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_AUTO:
		push_error("PC CONTROLS TEST: desktop inventory is not vertically scrollable")
		quit(1)
		return
	if journal_panel_scroll == null or journal_panel_scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_AUTO:
		push_error("PC CONTROLS TEST: desktop journal panel is not vertically scrollable")
		quit(1)
		return
	var inventory_style := inventory_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if inventory_style == null or inventory_style.corner_radius_top_left != 0 or inventory_style.border_width_left < 3 or inventory_style.shadow_size < 8:
		push_error("PC CONTROLS TEST: dark pixel panel styling is missing")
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
	var viewport_width: float = game.get_viewport_rect().size.x
	var expected_rail_width: float = minf(100.0, maxf(76.0, (viewport_width - 24.0) * 0.18))
	var expected_rail_x: float = viewport_width - expected_rail_width - 14.0
	if ability_button == null or ability_button.position.distance_to(Vector2(expected_rail_x, 12.0)) > 1.0 or ability_button.size.x > expected_rail_width + 1.0:
		push_error("PC CONTROLS TEST: responsive right-side PC HUD layout is incorrect")
		quit(1)
		return
	if message_label.position.x + message_label.size.x > expected_rail_x - 11.0:
		push_error("PC CONTROLS TEST: responsive interaction prompt overlaps action rail")
		quit(1)
		return
	if pc_hint.position.x < 0.0 or pc_hint.position.y < 0.0 or pc_hint.position.x + pc_hint.size.x > viewport_width + 1.0:
		push_error("PC CONTROLS TEST: desktop control hint exceeds viewport bounds")
		quit(1)
		return
	var settings_scroll := settings_panel.get_node_or_null("SettingsScroll") as ScrollContainer
	if settings_scroll == null or settings_scroll.vertical_scroll_mode != ScrollContainer.SCROLL_MODE_AUTO:
		push_error("PC CONTROLS TEST: desktop settings are not vertically scrollable")
		quit(1)
		return
	var inventory_buttons: Array = game.get("inventory_slot_buttons")
	if inventory_buttons.size() != 6:
		push_error("PC CONTROLS TEST: six inventory slots are not present")
		quit(1)
		return
	var first_slot := inventory_buttons[0] as Button
	if first_slot.icon == null:
		push_error("PC CONTROLS TEST: detailed inventory icon atlas is missing")
		quit(1)
		return
	var journal_style := journal_panel.get_theme_stylebox("panel") as StyleBoxFlat
	if journal_style == null or journal_style.border_width_left < 3:
		push_error("PC CONTROLS TEST: animated journal frame style is missing")
		quit(1)
		return
	var original_viewport: Vector2 = game.get_viewport_rect().size
	for test_size in [Vector2(960, 540), Vector2(1280, 720), Vector2(1920, 1080)]:
		game.get_viewport().size = test_size
		await process_frame
		var resized_inventory := game.get("inventory_panel") as Control
		var resized_journal := game.get("journal_panel") as Control
		if resized_inventory.position.x < 0.0 or resized_inventory.position.y < 0.0 or resized_inventory.position.x + resized_inventory.size.x > test_size.x + 1.0 or resized_inventory.position.y + resized_inventory.size.y > test_size.y + 1.0:
			push_error("PC CONTROLS TEST: inventory panel failed resolution scaling at " + str(test_size))
			quit(1)
			return
		if resized_journal.position.x < 0.0 or resized_journal.position.y < 0.0 or resized_journal.position.x + resized_journal.size.x > test_size.x + 1.0 or resized_journal.position.y + resized_journal.size.y > test_size.y + 1.0:
			push_error("PC CONTROLS TEST: journal panel failed resolution scaling at " + str(test_size))
			quit(1)
			return
	game.get_viewport().size = original_viewport
	await process_frame
	print("PC controls: Android overlay separate; dark pixel-art inventory/journal panels stay in bounds and scroll; settings scroll; 16:9 HUD adapts without overlap")
	game.queue_free()
	await process_frame
	quit(0)
