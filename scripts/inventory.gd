extends RefCounted
class_name DeadonionInventory

const MAX_SLOTS := 6
const SAVE_SLOT_COUNT := 3
const SAVE_PREFIX := "user://deadonion_slot_"
const ITEMS := {
	"ashglass_heart": {"name": "Ashglass Heart", "description": "A cinder-heart sealed inside smoky violet glass.", "kind": "charm", "effect": "Rare victory relic: steadies the bearer against hostile strikes."},
	"thornbound_sigil": {"name": "Thornbound Sigil", "description": "A living sigil grown from the Thorn Stalker's crown.", "kind": "focus", "effect": "Rare victory relic: sharpens the timing of active relic casts."},
	"wraithveil_cloak": {"name": "Wraithveil Cloak", "description": "A pale veil that remembers the shape of the Ash Wraith.", "kind": "cloak", "effect": "Rare victory relic: grants a brief veil-step after an ability."},
	"verdant_heart": {"name": "Verdant Heart", "description": "A living heartwood core still beating beneath a crown of roots.", "kind": "charm", "effect": "Arena victory relic: its quiet pulse strengthens the bearer."},
	"prism_of_silence": {"name": "Prism of Silence", "description": "A mirror prism that holds a reflection after the room goes dark.", "kind": "focus", "effect": "Arena victory relic: a shard of the Abbess’s reflected memory."},
	"eclipse_mantle": {"name": "Eclipse Mantle", "description": "A dusk-woven mantle carrying the Seraph’s last falling star.", "kind": "cloak", "effect": "Arena victory relic: a mantle woven from the edge of the eclipse."},
	"root_crown_essence": {"name": "Crownroot Essence", "description": "A flawless echo of the Root-Crowned, still warm with spring light.", "kind": "charm", "effect": "Equipped passive: +10% movement speed; shares the charm slot."},
	"abbess_reflection": {"name": "The Abbess’s True Reflection", "description": "A reflection that remained whole through every fracture.", "kind": "focus", "effect": "Equipped passive: +8% movement speed; shares the focus slot."},
	"seraph_starheart": {"name": "Seraph Starheart", "description": "A quiet star sealed at the heart of the eclipse.", "kind": "cloak", "effect": "Equipped passive: +15% movement speed; shares the cloak slot."},
	"crownroot_tear": {"name": "Crownroot Tear", "description": "A living drop of amber sap, found in the hidden chamber beyond the Root-Crowned.", "kind": "charm", "effect": "Rare post-arena relic: a quiet pulse strengthens the bearer after a flawless strike."},
	"abbess_mirrorheart": {"name": "Abbess Mirrorheart", "description": "A clear heart of mirrored glass that keeps one unbroken reflection.", "kind": "focus", "effect": "Rare post-arena relic: reveals a brief glimmer after a successful dodge."},
	"seraph_choir_ember": {"name": "Seraph Choir Ember", "description": "A warm ember carrying the last note of the Eclipse Seraph’s choir.", "kind": "cloak", "effect": "Rare post-arena relic: leaves a short veil of starlight after an ability."},

	"crownroot_warden": {"name": "Crownroot Warden", "description": "A guardian grown around the first buried crown.", "kind": "charm", "effect": "Secret boss relic: +12% movement speed."},
	"glass_choir_matron": {"name": "Glass Choir Matron", "description": "A many-voiced reflection bound inside a crystal reliquary.", "kind": "focus", "effect": "Secret boss relic: +12% movement speed."},
	"nullstar_archon": {"name": "Nullstar Archon", "description": "The starless choir's last keeper, wearing a ring of extinguished suns.", "kind": "cloak", "effect": "Secret boss relic: +12% movement speed."},
	"triune_coda": {"name": "Triune Coda", "description": "Three remembered endings braided into one quiet refrain.", "kind": "focus", "effect": "Exclusive gallery reward: +12% movement speed and a permanent record of the three secret endings."},
	"threefold_seal": {"name": "Threefold Seal", "description": "A seal formed when root, reflection and star answered together.", "kind": "charm", "effect": "Exclusive gallery reward: +10% movement speed; its mark opens the fourth page."},
	"unwritten_star": {"name": "Unwritten Star", "description": "The first light beyond all three endings, carried from the hidden fourth page.", "kind": "cloak", "effect": "Fourth ending keepsake: +18% movement speed."},
	"witness_lantern": {"name": "Witness Lantern", "description": "A small lantern entrusted by the First Witness, carrying the light of a world that has not yet been written.", "kind": "focus", "effect": "Final chamber keepsake: +12% movement speed when equipped."},
	"bestiary_crown": {"name": "Crown of Ten Names", "description": "A dark-gold crown bearing ten tiny portraits, each awakened by a remembered encounter.", "kind": "quest", "effect": "Unique completion keepsake: awarded for discovering all ten bestiary entries."},
	"sealed_relic": {"name": "Sealed Relic", "description": "A violet seal hums softly. It steadies nearby runes.", "kind": "focus", "effect": "Passive: +8% movement. Active: Seal Unbound reveals inscriptions."},
	"ash_coin": {"name": "Ashen Coin", "description": "A coin warmed by a forgotten ember.", "kind": "charm", "effect": "Passive: +5% movement. Active: Coinsong marks hidden treasure."},
	"moon_shard": {"name": "Moon Shard", "description": "A pale crystal that catches absent moonlight.", "kind": "focus", "effect": "Passive: +8% movement. Active: Moon Echo outlines creatures."},
	"root_key": {"name": "Rootbound Key", "description": "A living wooden key. Its grooves point toward hidden stonework.", "kind": "quest", "effect": "Reveals the sealed passage."},
	"old_charm": {"name": "Old Charm", "description": "A cracked charm tied with burgundy thread.", "kind": "charm", "effect": "Passive: +5% movement. Active: Quiet Ward reveals runes."},
	"ember_locket": {"name": "Ember Locket", "description": "A tiny furnace glows behind cloudy glass.", "kind": "charm", "effect": "Passive: +15% movement. Active: Ember Heart grants a speed surge."},
	"dusk_focus": {"name": "Dusk Focus", "description": "A dark crystal that sharpens the mage's sense of direction.", "kind": "focus", "effect": "Passive: +8% movement. Active: Dusk Map outlines creature paths."},
	"rootweave_cloak": {"name": "Rootweave Mantle", "description": "A mantle woven from silver roots. It moves when no wind blows.", "kind": "cloak", "effect": "Passive: +15% movement. Active: Mothstep grants a swift passage."},
	"dewglass_seed": {"name": "Dewglass Seed", "description": "A translucent seed holding the green hush of the conservatory.", "kind": "quest", "effect": "Secret keepsake: its light records the Root Hollow's quiet growth."},
	"echo_thimble": {"name": "Echo Thimble", "description": "A tiny silver cup that catches one forgotten note.", "kind": "quest", "effect": "Secret keepsake: it preserves a fragment of the Hush Moth's song."},
	"rootheart_lantern": {"name": "Rootheart Lantern", "description": "A seed lantern lit by the Rootling's oldest memory.", "kind": "quest", "effect": "Secret keepsake: its glow remembers paths through living stone."},
	"mothsong_spindle": {"name": "Mothsong Spindle", "description": "A silver spindle wound with a single unbroken note.", "kind": "quest", "effect": "Secret keepsake: it holds the Hush Moth's hidden lullaby."},
	"silver_fern_heart": {"name": "Silver Fern Heart", "description": "A pale heart-shaped fern pressed between two layers of glass.", "kind": "quest", "effect": "Secret keepsake: it preserves the final chord of the Conservatory."},
	"hush_bell_fragment": {"name": "Hush Bell Fragment", "description": "A broken bell shard that rings only when the room is empty.", "kind": "quest", "effect": "Secret keepsake: it remembers the companions' joined call."},
	"fivefold_seed": {"name": "Fivefold Seed", "description": "A seed with five tiny chambers, each holding a different companion's warmth.", "kind": "quest", "effect": "Secret keepsake: it carries the shared rhythm of five trusted presences."},
	"concordance_compass": {"name": "Concordance Compass", "description": "A small compass whose needle points toward the nearest remembered voice.", "kind": "quest", "effect": "Secret keepsake: it remembers the path made by companions acting together."},
	"starroot_lens": {"name": "Starroot Lens", "description": "A violet lens grown around a seed of night sky.", "kind": "quest", "effect": "Secret keepsake: it reveals the quiet geometry of the Rootbound Observatory."},
	"nightroot_crown": {"name": "Nightroot Crown", "description": "A circlet of dark roots holding five dim points of starlight.", "kind": "quest", "effect": "Secret keepsake: it remembers the five companions’ vigil."},
	"first_dawn_seed": {"name": "First Dawn Seed", "description": "A pale seed warmed by the first light to reach the buried vault.", "kind": "quest", "effect": "Secret keepsake: it carries the opening note of the final theme."},
	"last_star_fragment": {"name": "Last Star Fragment", "description": "A small piece of the sky that existed before the observatory.", "kind": "quest", "effect": "Secret keepsake: it completes the First Dawn Vault’s memory chord."},
	"keeper_thread": {"name": "Keeper Thread", "description": "A strand from the Rootkeeper’s mantle, still warm with five remembered voices.", "kind": "quest", "effect": "Secret keepsake: it binds the five companion seals into one memory."},
	"dawn_remnant": {"name": "Dawn Remnant", "description": "A quiet fleck of light left after the last remembrance.", "kind": "quest", "effect": "Secret keepsake: proof that the first journey reached its ending."}
}
var items: Array[String] = []
var equipped: Dictionary = {"charm": "", "focus": "", "cloak": ""}
var opened_chests: Array[String] = []
var room_index := 0
var altar_used := false
var secret_unlocked := false
var selected_slot := 0
var save_slot := 1
var quest_flags: Array[String] = []
var journal_entries: Array[String] = []
var puzzle_states: Dictionary = {"echo_gallery": 0, "rain_archive": 0}

func save_path(slot: int = -1) -> String:
	var target := save_slot if slot < 0 else clampi(slot, 1, SAVE_SLOT_COUNT)
	return SAVE_PREFIX + str(target) + ".cfg"

func load_game(slot: int = 1) -> void:
	save_slot = clampi(slot, 1, SAVE_SLOT_COUNT)
	var config := ConfigFile.new()
	var load_error := config.load(save_path())
	var migrated_legacy := false
	if load_error != OK and save_slot == 1:
		load_error = config.load("user://deadonion_save.cfg")
		migrated_legacy = load_error == OK
	if load_error != OK:
		_reset_run_state()
		return
	var stored: Variant = config.get_value("inventory", "items", PackedStringArray())
	items.clear()
	for item_id in stored:
		if ITEMS.has(str(item_id)) and items.size() < MAX_SLOTS and not items.has(str(item_id)):
			items.append(str(item_id))
	var stored_equipped: Variant = config.get_value("inventory", "equipped", {})
	equipped = {"charm": "", "focus": "", "cloak": ""}
	for kind in equipped.keys():
		var item_id := str(stored_equipped.get(kind, ""))
		if item_id in items and str(ITEMS[item_id].kind) == kind:
			equipped[kind] = item_id
	opened_chests.clear()
	for chest_id in config.get_value("world", "opened_chests", PackedStringArray()):
		opened_chests.append(str(chest_id))
	room_index = clampi(int(config.get_value("world", "room_index", 0)), 0, 21)
	puzzle_states = config.get_value("world", "puzzle_states", {"echo_gallery": 0, "rain_archive": 0})
	altar_used = bool(config.get_value("world", "altar_used", false))
	secret_unlocked = bool(config.get_value("world", "secret_unlocked", false)) or items.has("root_key")
	selected_slot = clampi(int(config.get_value("inventory", "selected_slot", 0)), 0, MAX_SLOTS - 1)
	quest_flags.clear()
	for flag in config.get_value("journal", "flags", PackedStringArray()):
		quest_flags.append(str(flag))
	journal_entries.clear()
	for entry in config.get_value("journal", "entries", PackedStringArray()):
		journal_entries.append(str(entry))
	_rebuild_stats_from_flags()
	_refresh_achievements()
	save_game()

func _reset_run_state() -> void:
	items.clear()
	equipped = {"charm": "", "focus": "", "cloak": ""}
	opened_chests.clear()
	room_index = 0
	altar_used = false
	secret_unlocked = false
	selected_slot = 0
	quest_flags.clear()
	journal_entries.clear()
	puzzle_states = {"echo_gallery": 0, "rain_archive": 0}

func start_new_game(slot: int) -> void:
	save_slot = clampi(slot, 1, SAVE_SLOT_COUNT)
	_reset_run_state()
	save_game()

func can_begin_new_game_plus() -> bool:
	return has_quest_flag("ending_memory") and has_quest_flag("ending_release") and has_quest_flag("ending_secret")

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("inventory", "items", PackedStringArray(items))
	config.set_value("inventory", "selected_slot", selected_slot)
	config.set_value("inventory", "equipped", equipped)
	config.set_value("world", "room_index", room_index)
	config.set_value("world", "altar_used", altar_used)
	config.set_value("world", "secret_unlocked", secret_unlocked)
	config.set_value("world", "opened_chests", PackedStringArray(opened_chests))
	config.set_value("world", "puzzle_states", puzzle_states)
	config.set_value("journal", "flags", PackedStringArray(quest_flags))
	config.set_value("journal", "entries", PackedStringArray(journal_entries))
	var error := config.save(save_path())
	if error != OK:
		push_warning("Could not save DEADONION slot %d: %s" % [save_slot, error_string(error)])

func switch_slot(slot: int) -> void:
	save_game()
	load_game(slot)

func relationship_level(creature_id: String) -> int:
	return clampi(int(puzzle_states.get("relationship_" + creature_id, 0)), 0, 3)

func improve_relationship(creature_id: String, amount: int = 1) -> int:
	var key := "relationship_" + creature_id
	var next_level := clampi(int(puzzle_states.get(key, 0)) + amount, 0, 3)
	puzzle_states[key] = next_level
	if next_level >= 3:
		record_event("companion_devoted_" + creature_id, creature_id.replace("_", " ").capitalize() + " became a Devoted companion.")
	_refresh_achievements()
	save_game()
	return next_level

func has_quest_flag(flag: String) -> bool:
	return quest_flags.has(flag)

func record_event(flag: String, entry: String) -> void:
	if quest_flags.has(flag):
		return
	quest_flags.append(flag)
	journal_entries.append(entry)
	if journal_entries.size() > 40:
		journal_entries.pop_front()
	_track_event_stat(flag)
	_refresh_achievements()
	save_game()

func _rebuild_stats_from_flags() -> void:
	var rooms := 0
	var relics := 0
	var memories := 0
	var endings := 0
	var trials := 0
	var epilogues := 0
	var ngplus_rooms := 0
	var ngplus_companion_quests := 0
	var ngplus_bosses := 0
	for flag in quest_flags:
		if flag.begins_with("room_seen_"):
			rooms += 1
		elif flag.begins_with("relic_"):
			relics += 1
		elif flag.begins_with("hidden_memory_"):
			memories += 1
		elif flag in ["ending_memory", "ending_release", "ending_secret"]:
			endings += 1
		elif flag in ["afterglow_trial_echo", "afterglow_trial_bonds", "afterglow_trial_final"]:
			trials += 1
		elif flag.begins_with("epilogue_companion_"):
			epilogues += 1
		elif flag.begins_with("ngplus_room_seen_"):
			ngplus_rooms += 1
		elif flag.begins_with("ngplus_companion_"):
			ngplus_companion_quests += 1
		elif flag == "ngplus_boss_complete":
			ngplus_bosses += 1
	puzzle_states["stat_rooms_discovered"] = maxi(int(puzzle_states.get("stat_rooms_discovered", 0)), rooms)
	puzzle_states["stat_relics_found"] = maxi(int(puzzle_states.get("stat_relics_found", 0)), relics)
	puzzle_states["stat_memories_found"] = maxi(int(puzzle_states.get("stat_memories_found", 0)), memories)
	puzzle_states["stat_endings_unlocked"] = maxi(int(puzzle_states.get("stat_endings_unlocked", 0)), endings)
	puzzle_states["stat_afterglow_trials"] = maxi(int(puzzle_states.get("stat_afterglow_trials", 0)), trials)
	puzzle_states["stat_epilogue_interactions"] = maxi(int(puzzle_states.get("stat_epilogue_interactions", 0)), epilogues)
	puzzle_states["stat_ngplus_secret_rooms"] = maxi(int(puzzle_states.get("stat_ngplus_secret_rooms", 0)), ngplus_rooms)
	puzzle_states["stat_ngplus_companion_quests"] = maxi(int(puzzle_states.get("stat_ngplus_companion_quests", 0)), ngplus_companion_quests)
	puzzle_states["stat_ngplus_bosses"] = maxi(int(puzzle_states.get("stat_ngplus_bosses", 0)), ngplus_bosses)

func _track_event_stat(flag: String) -> void:
	if flag.begins_with("room_seen_"):
		puzzle_states["stat_rooms_discovered"] = int(puzzle_states.get("stat_rooms_discovered", 0)) + 1
	elif flag.begins_with("relic_"):
		puzzle_states["stat_relics_found"] = int(puzzle_states.get("stat_relics_found", 0)) + 1
	elif flag.begins_with("hidden_memory_"):
		puzzle_states["stat_memories_found"] = int(puzzle_states.get("stat_memories_found", 0)) + 1
	elif flag in ["ending_memory", "ending_release", "ending_secret"]:
		puzzle_states["stat_endings_unlocked"] = int(puzzle_states.get("stat_endings_unlocked", 0)) + 1
	elif flag in ["afterglow_trial_echo", "afterglow_trial_bonds", "afterglow_trial_final"]:
		puzzle_states["stat_afterglow_trials"] = int(puzzle_states.get("stat_afterglow_trials", 0)) + 1
	elif flag.begins_with("epilogue_companion_"):
		puzzle_states["stat_epilogue_interactions"] = int(puzzle_states.get("stat_epilogue_interactions", 0)) + 1
	elif flag.begins_with("ngplus_companion_"):
		puzzle_states["stat_ngplus_companion_quests"] = int(puzzle_states.get("stat_ngplus_companion_quests", 0)) + 1
	elif flag == "ngplus_boss_complete":
		puzzle_states["stat_ngplus_bosses"] = int(puzzle_states.get("stat_ngplus_bosses", 0)) + 1
	elif flag.begins_with("ngplus_room_seen_"):
		puzzle_states["stat_ngplus_secret_rooms"] = int(puzzle_states.get("stat_ngplus_secret_rooms", 0)) + 1

func stat_value(stat_id: String) -> int:
	return maxi(0, int(puzzle_states.get("stat_" + stat_id, 0)))

func record_stat(stat_id: String, amount: int = 1) -> void:
	var key := "stat_" + stat_id
	puzzle_states[key] = maxi(0, int(puzzle_states.get(key, 0)) + amount)
	_refresh_achievements()
	save_game()

func _refresh_achievements() -> void:
	var devoted_count := 0
	for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		if relationship_level(companion_id) >= 3:
			devoted_count += 1
	var rooms := stat_value("rooms_discovered")
	var relics := stat_value("relics_found")
	var memories := stat_value("memories_found")
	var endings := stat_value("endings_unlocked")
	var trials := stat_value("afterglow_trials")
	var epilogues := stat_value("epilogue_interactions")
	var all_ngplus_rooms := bool(puzzle_states.get("ngplus_meta_room_11", false)) and bool(puzzle_states.get("ngplus_meta_room_12", false)) and bool(puzzle_states.get("ngplus_meta_room_13", false))
	var all_ngplus_companions := true
	for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		if not bool(puzzle_states.get("ngplus_meta_companion_" + companion_id, false)):
			all_ngplus_companions = false
	var achievements := [
		["first_steps", has_quest_flag("room_seen_0"), "FIRST STEPS — Enter the Hollow Sanctum."],
		["five_rooms", rooms >= 5, "ROOMKEEPER — Discover five rooms."],
		["all_rooms", rooms >= 11, "NO ROOM LEFT — Discover all eleven rooms."],
		["first_keepsake", relics >= 1, "A SMALL LIGHT — Recover a keepsake."],
		["relic_archivist", relics >= 15, "RELIC ARCHIVIST — Record fifteen keepsakes."],
		["first_memory", memories >= 1, "REMEMBERED — Recover a hidden memory."],
		["all_memories", memories >= 3, "THREE PROMISES — Recover all hidden memories."],
		["first_ending", endings >= 1, "THE PAGE TURNS — Unlock an ending."],
		["all_endings", endings >= 3, "THREE WAYS HOME — Unlock all three endings."],
		["afterglow_found", has_quest_flag("room_seen_10"), "BEYOND THE PAGE — Discover the Afterglow Chamber."],
		["afterglow_trials", trials >= 3, "AFTERGLOW TESTED — Complete all secret trials."],
		["five_devoted", devoted_count >= 5, "FIVE DEVOTED — Deepen every companion bond."],
		["epilogue_circle", epilogues >= 5, "STILL TOGETHER — Share a post-finale moment with every companion."],
		["first_cycle", int(puzzle_states.get("ngplus_cycle", 0)) >= 1, "SECOND STORY — Begin a New Game+ cycle."],
		["five_companion_trials", all_ngplus_companions, "FIVE PROMISES — Complete every companion trial."],
		["afterglow_boss", has_quest_flag("ngplus_boss_complete"), "THE LAST ECHO — Resolve the Afterglow guardian."],
		["two_cycles", int(puzzle_states.get("ngplus_cycle", 0)) >= 2, "WORLDS WITHIN WORLDS — Begin a second New Game+ cycle."],
		["three_secrets", all_ngplus_rooms, "HIDDEN HORIZONS — Discover all three new chambers."],
		["cycle_secret", has_quest_flag("ending_cycle_secret"), "THE SIXTH LIGHT — Complete the secret ending beyond three cycles."]
	]
	for achievement in achievements:
		var achievement_id := str(achievement[0])
		if bool(achievement[1]) and not has_quest_flag("achievement_" + achievement_id):
			quest_flags.append("achievement_" + achievement_id)
			journal_entries.append("Achievement unlocked: " + str(achievement[2]))
			if journal_entries.size() > 40:
				journal_entries.pop_front()

func mark_ngplus_room_found(room_id: int) -> void:
	if room_id >= 11 and room_id <= 13:
		puzzle_states["ngplus_meta_room_" + str(room_id)] = true
		_refresh_achievements()
		save_game()

func mark_ngplus_companion_complete(companion_id: String) -> void:
	if companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		puzzle_states["ngplus_meta_companion_" + companion_id] = true
		_refresh_achievements()
		save_game()

func grant_ngplus_companion_reward(companion_id: String) -> bool:
	if not (companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]):
		return false
	var reward_key := "ngplus_reward_" + companion_id
	if bool(puzzle_states.get(reward_key, false)):
		return false
	puzzle_states[reward_key] = true
	puzzle_states["ngplus_meta_reward_" + companion_id] = true
	puzzle_states["ngplus_reward_shards"] = int(puzzle_states.get("ngplus_reward_shards", 0)) + 1
	puzzle_states["stat_companion_blessings"] = int(puzzle_states.get("stat_companion_blessings", 0)) + 1
	var cycle := new_game_plus_cycle()
	record_event("ngplus_reward_" + companion_id + "_cycle_" + str(cycle), "Companion reward earned: " + companion_id.replace("_", " ").capitalize() + ".")
	save_game()
	return true

func new_game_plus_cycle() -> int:
	return maxi(0, int(puzzle_states.get("ngplus_cycle", 0)))

func difficulty_level() -> int:
	return clampi(int(puzzle_states.get("ngplus_difficulty", 1)), 0, 2)

func set_difficulty(level: int) -> void:
	puzzle_states["ngplus_difficulty"] = clampi(level, 0, 2)
	puzzle_states["ngplus_boss_sequence"] = 0
	save_game()

func begin_new_game_plus() -> int:
	if not can_begin_new_game_plus():
		return 0
	var next_cycle := new_game_plus_cycle() + 1
	var crown_already_unlocked := bool(puzzle_states.get("ngplus_crown_unlocked", false)) or has_quest_flag("ngplus_boss_complete")
	var preserved_flags: Array[String] = []
	for flag in quest_flags:
		if flag.begins_with("ngplus_companion_") or flag == "ngplus_boss_complete" or flag == "ngplus_mirror_gate":
			continue
		preserved_flags.append(flag)
	quest_flags = preserved_flags
	puzzle_states["ngplus_cycle"] = next_cycle
	puzzle_states["ngplus_active"] = true
	puzzle_states["ngplus_room_visits"] = 0
	puzzle_states["ngplus_boss_sequence"] = 0
	puzzle_states["ngplus_mirror_sequence"] = 0
	puzzle_states["ngplus_crown_unlocked"] = crown_already_unlocked
	for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		puzzle_states["ngplus_quest_" + companion_id] = 0
		puzzle_states["ngplus_reward_" + companion_id] = false
	room_index = 0
	record_event("ngplus_cycle_" + str(next_cycle), "New Game+ cycle %d began. Story endings, memories, keepsakes, relationships and achievements remain recorded." % next_cycle)
	save_game()
	return next_cycle

func add_item(item_id: String) -> bool:
	if not ITEMS.has(item_id) or items.has(item_id) or items.size() >= MAX_SLOTS:
		return false
	items.append(item_id)
	selected_slot = items.size() - 1
	if item_id == "root_key":
		secret_unlocked = true
	save_game()
	return true

func equip_selected() -> bool:
	var item_id := selected_item_id()
	if item_id.is_empty():
		return false
	var kind := str(ITEMS[item_id].kind)
	if not equipped.has(kind) or kind == "quest":
		return false
	equipped[kind] = "" if str(equipped[kind]) == item_id else item_id
	save_game()
	return true

func drop_selected() -> String:
	var item_id := selected_item_id()
	if item_id.is_empty():
		return ""
	for kind in equipped.keys():
		if str(equipped[kind]) == item_id:
			equipped[kind] = ""
	items.remove_at(selected_slot)
	selected_slot = clampi(selected_slot, 0, max(0, items.size() - 1))
	save_game()
	return item_id

func is_equipped(item_id: String) -> bool:
	for value in equipped.values():
		if str(value) == item_id:
			return true
	return false

func equipped_ability() -> String:
	if not str(equipped.get("charm", "")).is_empty():
		var charm := str(equipped.charm)
		return "ember_step" if charm == "ember_locket" else "wisp_lure"
	if not str(equipped.get("cloak", "")).is_empty():
		return "root_veil"
	if not str(equipped.get("focus", "")).is_empty():
		return "lunar_step"
	return ""

func movement_bonus() -> float:
	var bonus := 0.0
	for item_id in equipped.values():
		if not str(item_id).is_empty():
			match str(item_id):
				"ember_locket", "rootweave_cloak", "seraph_choir_ember": bonus += 0.15
				"dusk_focus", "sealed_relic", "moon_shard", "abbess_mirrorheart": bonus += 0.08
				"crownroot_tear", "crownroot_warden", "glass_choir_matron", "nullstar_archon", "triune_coda": bonus += 0.12
				"threefold_seal": bonus += 0.10
				"unwritten_star": bonus += 0.18
				"witness_lantern": bonus += 0.12
				_: bonus += 0.05
	return minf(bonus, 0.35)

func has_item(item_id: String) -> bool:
	return items.has(item_id)

func has_opened_chest(chest_id: String) -> bool:
	return opened_chests.has(chest_id)

func mark_chest_opened(chest_id: String) -> void:
	if not opened_chests.has(chest_id):
		opened_chests.append(chest_id)
		save_game()

func item_name(item_id: String) -> String:
	return str(ITEMS.get(item_id, {}).get("name", "Unknown"))

func item_description(item_id: String) -> String:
	if not ITEMS.has(item_id):
		return "No description available."
	var data: Dictionary = ITEMS[item_id]
	var state := "  [EQUIPPED]" if is_equipped(item_id) else ""
	return str(data.description) + "\n" + str(data.effect) + state

func selected_item_id() -> String:
	if selected_slot < 0 or selected_slot >= items.size():
		return ""
	return items[selected_slot]
