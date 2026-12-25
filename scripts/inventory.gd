extends RefCounted
class_name DeadonionInventory

const MAX_SLOTS := 6
const SAVE_PATH := "user://deadonion_save.cfg"
const ITEMS := {
	"sealed_relic": {"name": "Sealed Relic", "description": "A small relic sealed with a warm violet mark. The altar seems to recognise it."},
	"ash_coin": {"name": "Ashen Coin", "description": "A coin worn smooth by countless hands. A faint ember glows at its centre."},
	"moon_shard": {"name": "Moon Shard", "description": "A cool fragment of pale crystal. It catches light that is not present in the room."},
	"root_key": {"name": "Rootbound Key", "description": "A wooden key grown around an old iron tooth. Its grain moves like a living root."},
	"old_charm": {"name": "Old Charm", "description": "A cracked charm tied with faded burgundy thread. Someone left it as a warning."}
}
var items: Array[String] = []
var room_index := 0
var altar_used := false
var selected_slot := 0

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var stored: Variant = config.get_value("inventory", "items", PackedStringArray())
	items.clear()
	for item_id in stored:
		if ITEMS.has(str(item_id)) and items.size() < MAX_SLOTS and not items.has(str(item_id)):
			items.append(str(item_id))
	room_index = clampi(int(config.get_value("world", "room_index", 0)), 0, 1)
	altar_used = bool(config.get_value("world", "altar_used", false))
	selected_slot = clampi(int(config.get_value("inventory", "selected_slot", 0)), 0, MAX_SLOTS - 1)

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("inventory", "items", PackedStringArray(items))
	config.set_value("inventory", "selected_slot", selected_slot)
	config.set_value("world", "room_index", room_index)
	config.set_value("world", "altar_used", altar_used)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_warning("Could not save DEADONION progress: %s" % error_string(error))

func add_item(item_id: String) -> bool:
	if not ITEMS.has(item_id) or items.has(item_id) or items.size() >= MAX_SLOTS:
		return false
	items.append(item_id)
	selected_slot = items.size() - 1
	save_game()
	return true

func has_item(item_id: String) -> bool:
	return items.has(item_id)

func item_name(item_id: String) -> String:
	return str(ITEMS.get(item_id, {}).get("name", "Unknown"))

func item_description(item_id: String) -> String:
	return str(ITEMS.get(item_id, {}).get("description", "No description available."))

func selected_item_id() -> String:
	if selected_slot < 0 or selected_slot >= items.size():
		return ""
	return items[selected_slot]
