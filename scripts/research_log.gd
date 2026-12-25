extends RefCounted
class_name DeadonionResearchLog

const QUESTS := {
	"first_contact": {"title": "A Presence in the Dust", "description": "Approach and observe one of the sanctum's strange inhabitants."},
	"old_runes": {"title": "The Altar Remembers", "description": "Examine the forgotten altar in the Hollow Sanctum."},
	"hidden_way": {"title": "Where Roots Divide", "description": "Find the Rootbound Key and enter the Veiled Reliquary."},
	"relic_hunter": {"title": "Relics of the Quiet", "description": "Open a treasure chest and record its contents."},
	"field_study": {"title": "Field Research", "description": "Discover three different kinds of creature."}
}
var completed: Array[String] = []
var discoveries: Dictionary = {}
var save_path := ""

func load_for_path(path: String) -> void:
	save_path = path + ".journal"
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	for quest_id in config.get_value("journal", "completed", PackedStringArray()):
		if QUESTS.has(str(quest_id)) and not completed.has(str(quest_id)):
			completed.append(str(quest_id))
	var stored: Variant = config.get_value("journal", "discoveries", {})
	discoveries = stored if stored is Dictionary else {}

func save() -> void:
	if save_path.is_empty():
		return
	var config := ConfigFile.new()
	config.set_value("journal", "completed", PackedStringArray(completed))
	config.set_value("journal", "discoveries", discoveries)
	var error := config.save(save_path)
	if error != OK:
		push_warning("Could not save DEADONION research journal: " + error_string(error))

func complete(quest_id: String) -> bool:
	if not QUESTS.has(quest_id) or completed.has(quest_id):
		return false
	completed.append(quest_id)
	save()
	return true

func record_discovery(species_id: String, display_name: String, note: String) -> bool:
	if discoveries.has(species_id):
		return false
	discoveries[species_id] = {"name": display_name, "note": note}
	if discoveries.size() >= 1:
		complete("first_contact")
	if discoveries.size() >= 3:
		complete("field_study")
	save()
	return true

func has_discovered(species_id: String) -> bool:
	return discoveries.has(species_id)

func summary() -> String:
	return "QUESTS %d/%d   CREATURES %d/4" % [completed.size(), QUESTS.size(), discoveries.size()]

func page_text() -> String:
	var lines := PackedStringArray(["FIELD JOURNAL", "", "QUESTS"])
	for quest_id in QUESTS:
		var data: Dictionary = QUESTS[quest_id]
		var mark := "[x]" if completed.has(quest_id) else "[ ]"
		lines.append("%s %s" % [mark, data.title])
		lines.append("   " + data.description)
	lines.append("")
	lines.append("CREATURE INDEX")
	if discoveries.is_empty():
		lines.append("No creatures recorded yet.")
	else:
		for species_id in discoveries:
			var entry: Dictionary = discoveries[species_id]
			lines.append("• " + str(entry.get("name", species_id)))
			lines.append("   " + str(entry.get("note", "")))
	return "\n".join(lines)
