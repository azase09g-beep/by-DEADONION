extends RefCounted
class_name DeadonionSettings

const SETTINGS_PATH := "user://deadonion_settings.cfg"
const QUALITY_PROFILES := {
	"LOW": {
		"redraw_interval": 0.16,
		"room_motes": 5,
		"fog_layers": 1,
		"dust_motes": 3,
		"root_count": 2,
		"mushroom_count": 2,
		"waterfall_count": 1,
		"drops_per_waterfall": 2,
		"reflection_count": 3,
		"glow_strength": 0.65
	},
	"MEDIUM": {
		"redraw_interval": 0.08,
		"room_motes": 14,
		"fog_layers": 3,
		"dust_motes": 8,
		"root_count": 4,
		"mushroom_count": 4,
		"waterfall_count": 2,
		"drops_per_waterfall": 4,
		"reflection_count": 7,
		"glow_strength": 1.0
	},
	"HIGH": {
		"redraw_interval": 0.05,
		"room_motes": 18,
		"fog_layers": 4,
		"dust_motes": 14,
		"root_count": 5,
		"mushroom_count": 5,
		"waterfall_count": 2,
		"drops_per_waterfall": 6,
		"reflection_count": 9,
		"glow_strength": 1.2
	}
}
const DEFAULT_BINDINGS := {
	"move_up": KEY_W,
	"move_left": KEY_A,
	"move_down": KEY_S,
	"move_right": KEY_D,
	"aim_up": KEY_UP,
	"aim_left": KEY_LEFT,
	"aim_down": KEY_DOWN,
	"aim_right": KEY_RIGHT,
	"ability": KEY_SPACE,
	"attack": KEY_F,
	"heavy_attack": KEY_G,
	"dodge": KEY_C,
	"ability_cycle": KEY_Q,
	"interact": KEY_E,
	"inventory_toggle": KEY_I,
	"journal_toggle": KEY_TAB,
	"pause": KEY_ESCAPE,
	"drop_item": KEY_CTRL,
	"fullscreen_toggle": KEY_F11
}

var settings_path := SETTINGS_PATH
var quality := "MEDIUM"
var bindings: Dictionary = {}

func _init(path: String = "") -> void:
	settings_path = path if not path.is_empty() else SETTINGS_PATH
	bindings = DEFAULT_BINDINGS.duplicate(true)

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		var stored_quality := str(config.get_value("graphics", "quality", "MEDIUM")).to_upper()
		quality = stored_quality if QUALITY_PROFILES.has(stored_quality) else "MEDIUM"
		var stored_bindings: Variant = config.get_value("controls", "bindings", {})
		if stored_bindings is Dictionary:
			for action in DEFAULT_BINDINGS.keys():
				var keycode := int(stored_bindings.get(action, DEFAULT_BINDINGS[action]))
				if _valid_keycode(keycode):
					bindings[action] = keycode
	apply_bindings()

func get_quality_profile() -> Dictionary:
	return QUALITY_PROFILES.get(quality, QUALITY_PROFILES["MEDIUM"]).duplicate(true)

func set_quality(value: String) -> bool:
	var candidate := value.to_upper()
	if not QUALITY_PROFILES.has(candidate):
		return false
	quality = candidate
	return save_settings()

func set_binding(action: String, keycode: int) -> bool:
	if not DEFAULT_BINDINGS.has(action) or not _valid_keycode(keycode):
		return false
	for other_action in bindings.keys():
		if str(other_action) != action and int(bindings[other_action]) == keycode:
			return false
	bindings[action] = keycode
	apply_bindings()
	return save_settings()

func get_binding_label(action: String) -> String:
	return OS.get_keycode_string(int(bindings.get(action, KEY_NONE)))

func save_settings() -> bool:
	var config := ConfigFile.new()
	config.set_value("graphics", "quality", quality)
	config.set_value("controls", "bindings", bindings)
	var error := config.save(settings_path)
	if error != OK:
		push_warning("Could not save DEADONION settings: %s" % error_string(error))
		return false
	return true

func apply_bindings() -> void:
	for action in DEFAULT_BINDINGS.keys():
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)
		InputMap.action_erase_events(action)
		var key_event := InputEventKey.new()
		key_event.physical_keycode = int(bindings.get(action, DEFAULT_BINDINGS[action]))
		InputMap.action_add_event(action, key_event)

func _valid_keycode(keycode: int) -> bool:
	return keycode > 0 and keycode not in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]
