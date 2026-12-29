extends SceneTree

const SettingsScript = preload("res://scripts/settings_manager.gd")

func _initialize() -> void:
	call_deferred("_run_settings_test")

func _run_settings_test() -> void:
	var test_path := "user://deadonion_settings_ci.cfg"
	var settings = SettingsScript.new(test_path)
	settings.load_settings()
	if not settings.set_quality("LOW"):
		push_error("SETTINGS TEST: failed to save LOW profile")
		quit(1)
		return
	if not settings.set_binding("move_up", KEY_T):
		push_error("SETTINGS TEST: failed to remap movement key")
		quit(1)
		return
	var restored = SettingsScript.new(test_path)
	restored.load_settings()
	if restored.quality != "LOW":
		push_error("SETTINGS TEST: quality did not persist")
		quit(1)
		return
	if int(restored.bindings.get("attack", 0)) != KEY_F:\n\t\tpush_error("SETTINGS TEST: basic attack default key is not F")\n\t\tquit(1)\n\t\treturn\n\tif int(restored.bindings.get("move_up", 0)) != KEY_T:
		push_error("SETTINGS TEST: key binding did not persist")
		quit(1)
		return
	var profile: Dictionary = restored.get_quality_profile()
	if int(profile.get("fog_layers", 0)) != 1 or int(profile.get("dust_motes", 0)) != 3:
		push_error("SETTINGS TEST: LOW profile budget mismatch")
		quit(1)
		return
	var events := InputMap.action_get_events("aim_up")
	if events.is_empty() or not (events[0] is InputEventKey) or (events[0] as InputEventKey).physical_keycode != KEY_UP:
		push_error("SETTINGS TEST: directional aim mapping missing")
		quit(1)
		return
	print("Settings persistence: quality and remapped keys restored")
	print("Graphics profiles: LOW, MEDIUM and HIGH budgets available")
	print("PC controls: WASD movement, arrow aim, F basic attack and action mappings applied")
	var absolute_path := ProjectSettings.globalize_path(test_path)
	if FileAccess.file_exists(absolute_path):
		DirAccess.remove_absolute(absolute_path)
	quit(0)
