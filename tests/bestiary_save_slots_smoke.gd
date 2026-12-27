extends SceneTree

const InventoryScript = preload("res://scripts/inventory.gd")

func _initialize() -> void:
	call_deferred("_run_bestiary_slot_test")

func _run_bestiary_slot_test() -> void:
	var inventory = InventoryScript.new()
	for slot in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
		inventory.start_new_game(slot)
		inventory.record_event("ci_bestiary_discovery_slot_%d" % slot, "CI bestiary discovery slot %d" % slot)
		inventory.record_event("ci_bestiary_origin_slot_%d" % slot, "CI bestiary origin slot %d" % slot)

	for slot in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
		inventory.load_game(slot)
		for expected_slot in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
			var discovery_flag := "ci_bestiary_discovery_slot_%d" % expected_slot
			var origin_flag := "ci_bestiary_origin_slot_%d" % expected_slot
			var should_exist := expected_slot == slot
			if inventory.has_quest_flag(discovery_flag) != should_exist:
				push_error("BESTIARY SLOT TEST: discovery flag isolation failed for slot %d" % slot)
				quit(1)
				return
			if inventory.has_quest_flag(origin_flag) != should_exist:
				push_error("BESTIARY SLOT TEST: origin flag isolation failed for slot %d" % slot)
				quit(1)
				return
		if not inventory.journal_entries.has("CI bestiary discovery slot %d" % slot):
			push_error("BESTIARY SLOT TEST: discovery journal text did not persist for slot %d" % slot)
			quit(1)
			return
		if not inventory.journal_entries.has("CI bestiary origin slot %d" % slot):
			push_error("BESTIARY SLOT TEST: origin journal text did not persist for slot %d" % slot)
			quit(1)
			return

	for slot in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
		var path := ProjectSettings.globalize_path(inventory.save_path(slot))
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)

	print("Bestiary persistence: discovery and origin flags isolated across all 3 save slots")
	quit(0)
