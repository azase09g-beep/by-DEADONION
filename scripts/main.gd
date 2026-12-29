extends Node2D

const ROOM_SIZE := Vector2(640, 360)
const TILE := 16
const ROOM_NAMES := ["The Hollow Sanctum", "The Rootbound Vestibule", "The Veiled Reliquary", "The Echo Gallery", "The Rain Archive", "The Silent Conservatory", "The Rootbound Observatory", "The First Dawn Vault", "The Keeper’s Wake", "The Unwritten Room", "The Afterglow Chamber", "The Fivefold Crossing", "The Mirror Orchard", "The Heart of Afterglow", "The Sixth Light Sanctum", "The Root Cathedral", "The Glass Ossuary", "The Eclipse Crucible", "The Crownroot Reliquary", "The Shattered Reflection", "The Starless Choir", "The Unwritten Throne"]
const InventoryScript = preload("res://scripts/inventory.gd")
const SettingsScript = preload("res://scripts/settings_manager.gd")
const CHARACTER_ATLAS = preload("res://assets/sprites/deadonion_character_atlas.png")
const INVENTORY_ICON_ATLAS: Texture2D = preload("res://assets/ui/deadonion_inventory_icons.svg")
const ENVIRONMENT_ATLAS: Texture2D = preload("res://assets/environment/deadonion_environment_atlas.svg")
const ROOM_DETAIL_ATLAS: Texture2D = preload("res://assets/environment/deadonion_room_detail_atlas.svg")
const INTERACTIVE_ATLAS: Texture2D = preload("res://assets/environment/deadonion_interactive_atlas.svg")
const ROOT_BOSS_ATLAS = preload("res://assets/sprites/deadonion_root_boss_atlas.svg")
const MIRROR_BOSS_ATLAS = preload("res://assets/sprites/deadonion_mirror_boss_atlas.svg")
const ECLIPSE_BOSS_ATLAS = preload("res://assets/sprites/deadonion_eclipse_boss_atlas.svg")
const ROOT_FINISHER_SHEET: Texture2D = preload("res://assets/sprites/finishers/root_crowned_finisher.png")
const MIRROR_FINISHER_SHEET: Texture2D = preload("res://assets/sprites/finishers/mirror_abbess_finisher.png")
const ECLIPSE_FINISHER_SHEET: Texture2D = preload("res://assets/sprites/finishers/eclipse_seraph_finisher.png")
const PICKUPS := [
	{"id": "sealed_relic", "room": 0, "position": Vector2(470, 220), "color": "#9d79c4"},
	{"id": "ash_coin", "room": 0, "position": Vector2(150, 270), "color": "#d18a53"},
	{"id": "moon_shard", "room": 1, "position": Vector2(470, 220), "color": "#9cc9df"},
	{"id": "root_key", "room": 1, "position": Vector2(170, 150), "color": "#8c9a62"},
	{"id": "old_charm", "room": 1, "position": Vector2(500, 290), "color": "#b77b91"},
	{"id": "dewglass_seed", "room": 5, "position": Vector2(535, 185), "color": "#b8d9a4", "requires": "conservatory_secret_open", "requires_bloom": true},
	{"id": "echo_thimble", "room": 5, "position": Vector2(565, 205), "color": "#a9c5d8", "requires": "conservatory_secret_open", "requires_bloom": true},
	{"id": "rootheart_lantern", "room": 5, "position": Vector2(530, 230), "color": "#b6d58b", "requires": "root_hollow_chorus_solved", "requires_bloom": true},
	{"id": "mothsong_spindle", "room": 5, "position": Vector2(610, 220), "color": "#c8b8dc", "requires": "root_hollow_chorus_solved", "requires_bloom": true},
	{"id": "silver_fern_heart", "room": 5, "position": Vector2(505, 205), "color": "#a9d0b3", "requires": "root_hollow_memory_solved", "requires_bloom": true},
	{"id": "hush_bell_fragment", "room": 5, "position": Vector2(590, 205), "color": "#d1c3e3", "requires": "root_hollow_memory_solved", "requires_bloom": true},
	{"id": "fivefold_seed", "room": 5, "position": Vector2(485, 322), "color": "#d8cf9b", "requires": "root_hollow_fivefold_solved", "requires_bloom": true},
	{"id": "concordance_compass", "room": 5, "position": Vector2(570, 322), "color": "#b8c8df", "requires": "root_hollow_fivefold_solved", "requires_bloom": true},
	{"id": "starroot_lens", "room": 6, "position": Vector2(320, 280), "color": "#d6c7ef", "requires": "root_observatory_resonance"},
	{"id": "nightroot_crown", "room": 7, "position": Vector2(245, 275), "color": "#9b8dbd", "requires": "root_observatory_concordance"},
	{"id": "first_dawn_seed", "room": 7, "position": Vector2(395, 275), "color": "#e3c88f", "requires": "root_observatory_concordance"},
	{"id": "last_star_fragment", "room": 7, "position": Vector2(320, 285), "color": "#d5e7f0", "requires": "rootbound_final_chord"},
	{"id": "keeper_thread", "room": 8, "position": Vector2(190, 285), "color": "#9babc7", "requires": "rootkeeper_trial_solved"},
	{"id": "dawn_remnant", "room": 9, "position": Vector2(450, 285), "color": "#e6c98e", "requires": "rootbound_ending_complete"}
]
var player: CharacterBody2D
var room_index := 0
var altar_used := false
var inventory_manager: DeadonionInventory
var settings_manager: RefCounted
var settings_layer: CanvasLayer
var settings_root: Control
var settings_panel: PanelContainer
var quality_selector: OptionButton
var settings_status_label: Label
var settings_binding_buttons: Dictionary = {}
var pending_rebind_action := ""
var settings_previous_player_processing := false
var key_rebind_event_consumed := false
var aim_direction := Vector2.ZERO
var message_label: Label
var inventory_label: Label
var interact_button: Button
var touch_controls: Control
var pc_controls_label: Label
var inventory_toggle_button: Button
var inventory_panel: PanelContainer
var inventory_description: Label
var inventory_slot_buttons: Array[Button] = []
var equip_button: Button
var drop_button: Button
var save_slot_buttons: Array[Button] = []
var ability_button: Button
var journal_button: Button
var journal_panel: PanelContainer
var journal_text: Label
var journal_scroll: ScrollContainer
var journal_bestiary_button: Button
var journal_bestiary_card: HBoxContainer
var journal_bestiary_portrait: TextureRect
var journal_bestiary_title: Label
var journal_bestiary_previous_button: Button
var journal_bestiary_next_button: Button
var journal_bestiary_filter_button: Button
var journal_bestiary_lore_button: Button
var bestiary_gallery_button: Button
var bestiary_gallery_panel: PanelContainer
var bestiary_gallery_portrait: TextureRect
var bestiary_gallery_title: Label
var bestiary_gallery_details: Label
var bestiary_gallery_status: Label
var bestiary_gallery_zoom: HSlider
var bestiary_gallery_index := 0
var bestiary_gallery_frame := 0
var bestiary_gallery_zoom_value := 1.0
var museum_hall_index := 0
var museum_history_slot := 1
var museum_diorama: TextureRect
var museum_hall_status: Label
var museum_history_status: Label
var museum_trophy_icon: TextureRect
var museum_hall_buttons: Array[Button] = []
var museum_history_buttons: Array[Button] = []
var museum_scene_tween: Tween
var museum_diorama_zoomed := false
var journal_bestiary_filter := "all"
var journal_bestiary_lore_page := false
var journal_bestiary_index := 0
var bestiary_notification_time := 0.0
var journal_page := "field"
var ability_cycle_button: Button
var ability_cycle_index := 0
var creatures: Array[Dictionary] = []
var companion_textures: Dictionary = {}
var companion_animation_atlas: Texture2D = null
var companion_animation_frames: Dictionary = {}
var companion_combo_time := 0.0
var companion_combo_kind := ""
var companion_combo_count := 0
var companion_combo_elapsed := 0.0
var companion_combo_stage := "idle"
var companion_combo_stage_index := 0
var companion_combo_participants: Array[String] = []
var companion_combo_relic := ""
var companion_combat_index := 0
var companion_combat_effect_time := 0.0
var companion_combat_effect_kind := ""
var companion_combat_target_position := Vector2.ZERO
var companion_combat_target_type := ""
var hostile_creatures: Array[Dictionary] = []
var hostile_atlas: Texture2D
var boss_atlas: Texture2D
var root_boss_atlas: Texture2D
var mirror_boss_atlas: Texture2D
var eclipse_boss_atlas: Texture2D
const CROWNROOT_SECRET_ATLAS: Texture2D = preload("res://assets/sprites/secret_bosses/crownroot_warden.svg")
const GLASS_CHOIR_SECRET_ATLAS: Texture2D = preload("res://assets/sprites/secret_bosses/glass_choir_matron.svg")
const NULLSTAR_SECRET_ATLAS: Texture2D = preload("res://assets/sprites/secret_bosses/nullstar_archon.svg")
const ENDING_ROOT_ART: Texture2D = preload("res://assets/endings/ending_root_remembers.svg")
const ENDING_GLASS_ART: Texture2D = preload("res://assets/endings/ending_true_reflection.svg")
const ENDING_NULL_ART: Texture2D = preload("res://assets/endings/ending_quiet_between_stars.svg")
const ENDING_FOURTH_ART: Texture2D = preload("res://assets/endings/ending_unwritten_star.svg")
const ENDING_WITNESS_ART: Texture2D = preload("res://assets/endings/ending_first_witness.svg")
var secret_boss_timer := 3.2
var secret_boss_windup := 0.0
var secret_boss_flash := 0.0
var secret_boss_animation := 0.0
var secret_boss_pattern_index := 0
var secret_boss_attack := "crown_bloom"
var secret_boss_target := Vector2.ZERO
var secret_boss_atlases: Array[Texture2D] = []
var secret_boss_intro_time := 0.0
var secret_boss_intro_elapsed := 0.0
var secret_boss_hit_time := 0.0
var secret_boss_death_time := 0.0
var secret_boss_death_elapsed := 0.0
var secret_boss_finisher_kind := ""
var secret_boss_ending_caption := ""
var secret_boss_player_frozen := false
var arena_boss_timer := 3.8
var arena_boss_windup := 0.0
var arena_boss_flash := 0.0
var arena_boss_attack := "root_bloom"
var arena_boss_target := Vector2.ZERO
var arena_boss_animation := 0.0
var arena_boss_intro := 0.0
var arena_boss_pattern_index := 0
var arena_boss_flawless := true
var arena_boss_cinematic_time := 0.0
var arena_boss_cinematic_elapsed := 0.0
var arena_boss_cinematic_kind := ""
var arena_boss_secret_phase_seen := false
var arena_boss_camera: Camera2D
var arena_boss_finisher_cue_mask := 0
var arena_boss_camera_zoom_base := Vector2.ONE
var arena_boss_camera_shake := 0.0
var hostile_death_effects: Array[Dictionary] = []
var rare_reward_cinematic_time := 0.0
var rare_reward_cinematic_name := ""
var guardian_ascension_cinematic_time := 0.0
var guardian_ascension_started := false
var guardian_intro_time := 0.0
var guardian_transformation_time := 0.0
var hostile_projectiles: Array[Dictionary] = []
var guardian_attack_kind := "pulse"
var guardian_attack_target := Vector2.ZERO
var guardian_attack_pattern_index := 0
var combat_health := 5
var combat_max_health := 5
var combat_invulnerability := 0.0
var combat_health_label: Label
var boss_attack_timer := 3.2
var boss_attack_windup := 0.0
var boss_attack_flash := 0.0
var boss_phase := 1
var companion_attack_anim := 0.0
var ability_cooldown := 0.0
var basic_attack_cooldown := 0.0
var basic_attack_flash := 0.0
var basic_attack_button: Button
var heavy_attack_button: Button
var dodge_button: Button
var heavy_attack_cooldown := 0.0
var heavy_attack_flash := 0.0
var dodge_cooldown := 0.0
var dodge_time := 0.0
var dodge_direction := Vector2.ZERO
var melee_combo_count := 0
var melee_combo_timer := 0.0
var enemy_hit_flash_time := 0.0
var ability_effect_time := 0.0
var treasure_reveal_time := 0.0
var rune_reveal_time := 0.0
var creature_reveal_time := 0.0
var concordance_pulse_time := 0.0
var concordance_animation_time := 0.0
var ambient_clock := 0.0
var ambient_redraw_accumulator := 0.0
var gallery_progress := 0
var archive_progress := 0
var ambience_audio: Node
var dialogue_panel: PanelContainer
var dialogue_text: Label
var dialogue_choice_buttons: Array[Button] = []
var active_dialogue_id := ""
var finale_emote_time := 0.0
var finale_emote_kind := ""
var finale_cinematic_active := false
var finale_cinematic_time := 0.0
var finale_cinematic_stage := -1
var journal_memory_buttons: Array[Button] = []
var postgame_button: Button
var postgame_panel: PanelContainer
var postgame_text: Label
var postgame_action_buttons: Array[Button] = []
var postgame_section := "main"
var postgame_return_after_dialogue := false
var playtime_tick := 0.0
var ngplus_boss_animation := 0.0
var startup_layer: CanvasLayer
var startup_panel: PanelContainer
var startup_status_label: Label
var startup_slot_buttons: Array[Button] = []
var startup_continue_button: Button
var startup_new_game_button: Button
var startup_ngplus_button: Button
var startup_selected_slot := 1
var startup_confirm_new_game := false
var journal_mode := "field"
var ngplus_journal_button: Button
var ending_gallery_button: Button
var ending_gallery_panel: PanelContainer
var ending_gallery_image: TextureRect
var ending_gallery_title: Label
var ending_gallery_description: Label
var ending_gallery_status: Label
var ending_gallery_buttons: Array[Button] = []
var ending_gallery_replay_button: Button
var ending_gallery_selected := 0
var ending_gallery_textures: Array[Texture2D] = []
var ending_gallery_replay_time := 0.0
var ending_gallery_replay_elapsed := 0.0
var ending_gallery_replay_index := -1
var ending_gallery_restore_player := false
var ending_gallery_replay_return_to_gallery := true
var unwritten_cinematic_stage := 0

func _draw_interactive_sprite(kind: int, point: Vector2, size: Vector2, lit: bool, phase: float = 0.0) -> void:
	if kind < 0 or kind > 5 or room_index < 0 or room_index >= ROOM_NAMES.size():
		return
	var pulse := 0.5 + 0.5 * sin(ambient_clock * 2.0 + phase)
	var tint := Color("#d9c6ed") if kind == 1 or kind == 4 else (Color("#b7d8e2") if kind == 2 or kind == 5 else Color("#e6d3a4"))
	if lit:
		_draw_pixel_light(point, tint, 0.30 + pulse * 0.16, maxf(size.x, size.y) * 0.9)
	var source := Rect2(float(kind * 32), float(room_index * 32), 32.0, 32.0)
	var float_offset := sin(ambient_clock * 1.7 + phase) * (1.0 if kind == 4 else 0.0)
	var target := Rect2(point - size * 0.5 + Vector2(0, float_offset), size)
	draw_texture_rect_region(INTERACTIVE_ATLAS, target, source)
	_draw_interactive_pixel_effect(kind, point, size, lit, phase, pulse, tint)


func _draw_interactive_pixel_effect(kind: int, point: Vector2, size: Vector2, lit: bool, phase: float, pulse: float, tint: Color) -> void:
	var cycle := fposmod(ambient_clock + phase, 5.2)
	var shimmer := 0.5 + 0.5 * sin(ambient_clock * 4.1 + phase)
	match kind:
		0:
			# Rune activation: a segmented halo and orbiting square sparks.
			if lit:
				draw_arc(point, size.x * (0.43 + pulse * 0.07), -0.35, TAU - 0.35, 16, Color(tint.r, tint.g, tint.b, 0.42 + pulse * 0.28), 1.0)
				for i in range(4):
					var rune_angle := ambient_clock * 0.8 + phase + float(i) * TAU / 4.0
					var spark := point + Vector2(cos(rune_angle), sin(rune_angle)) * (size.x * 0.52)
					draw_rect(Rect2(spark.round(), Vector2(2, 2)), Color("#fff0c4", 0.55 + shimmer * 0.35))
				draw_rect(Rect2(point.x - 1.0, point.y - size.y * 0.58, 2.0, 3.0), Color("#fff0c4", 0.55 + pulse * 0.4))
		1:
			# Seal fracture: hairline cracks stay visible; pixel shards burst during the break beat.
			if lit:
				draw_line(point + Vector2(-size.x * 0.22, -size.y * 0.20), point + Vector2(-size.x * 0.04, 0), Color("#f4e3bf", 0.72), 1.0)
				draw_line(point + Vector2(-size.x * 0.04, 0), point + Vector2(size.x * 0.18, size.y * 0.24), Color("#f4e3bf", 0.72), 1.0)
				draw_line(point + Vector2(size.x * 0.08, -size.y * 0.30), point + Vector2(-size.x * 0.04, 0), Color("#b7d8e2", 0.62), 1.0)
				if cycle < 0.62:
					var burst := 1.0 - cycle / 0.62
					for i in range(6):
						var seal_angle := phase + float(i) * TAU / 6.0
						var travel := size.x * (0.34 + (1.0 - burst) * 0.55)
						var shard := point + Vector2(cos(seal_angle), sin(seal_angle)) * travel
						draw_rect(Rect2(shard.round(), Vector2(2, 2)), Color("#f4e3bf", burst * 0.85))
		2:
			# Mirror gate opening: two counter-rotating rings and a bright threshold.
			if lit:
				draw_arc(point, size.x * (0.42 + pulse * 0.08), ambient_clock * 0.35, ambient_clock * 0.35 + PI * 1.45, 24, Color("#b7d8e2", 0.72), 1.5)
				draw_arc(point, size.x * 0.30, -ambient_clock * 0.28, -ambient_clock * 0.28 + PI * 1.2, 20, Color("#d9c6ed", 0.62), 1.0)
				draw_rect(Rect2(point.x - 1.0, point.y - size.y * 0.40, 2.0, size.y * 0.80), Color("#e7f2ef", 0.12 + pulse * 0.22))
		3:
			# Altar / reliquary: stacked pixel runes and a rising ember.
			draw_rect(Rect2(point.x - size.x * 0.34, point.y + size.y * 0.34, size.x * 0.68, 2.0), Color("#221b2a", 0.72))
			if lit:
				for i in range(3):
					var altar_y := point.y + size.y * 0.22 - float(i) * 5.0 - pulse * 2.0
					draw_rect(Rect2(point.x - 1.0, altar_y, 2.0, 2.0), Color("#ffe4a8", 0.62 + shimmer * 0.30))
				draw_arc(point, size.x * 0.48, PI * 1.12, PI * 1.88, 14, Color("#e6d3a4", 0.55), 1.0)
		4:
			# Relic glow: levitation, four-point pixel glints and a slow halo.
			if lit:
				draw_arc(point + Vector2(0, sin(ambient_clock * 1.7 + phase) * 2.0), size.x * (0.42 + pulse * 0.08), 0.0, TAU, 20, Color("#d9c6ed", 0.32 + shimmer * 0.25), 1.0)
				for i in range(4):
					var relic_angle := -ambient_clock * 0.7 + phase + float(i) * TAU / 4.0
					var glint := point + Vector2(cos(relic_angle) * size.x * 0.56, sin(relic_angle) * size.y * 0.52)
					draw_rect(Rect2(glint.round(), Vector2(2, 2)), Color("#fff0c4", 0.58 + pulse * 0.35))
		5:
			# Portal opening: expanding square motes and a breathing double threshold.
			if lit:
				var portal_radius := size.x * (0.36 + pulse * 0.10)
				draw_arc(point, portal_radius, ambient_clock * 0.22 + phase, ambient_clock * 0.22 + phase + TAU * 0.82, 28, Color(tint.r, tint.g, tint.b, 0.62), 1.5)
				draw_arc(point, portal_radius * 0.62, -ambient_clock * 0.18 - phase, -ambient_clock * 0.18 - phase + TAU * 0.72, 20, Color("#fff0c4", 0.46), 1.0)
				for i in range(4):
					var portal_angle := ambient_clock * 0.5 + phase + float(i) * TAU / 4.0
					var mote := point + Vector2(cos(portal_angle) * portal_radius, sin(portal_angle) * portal_radius)
					draw_rect(Rect2(mote.round(), Vector2(2, 2)), Color("#f4e3bf", 0.75))

func _is_desktop_build() -> bool:
	return not OS.has_feature("mobile") and not OS.has_feature("web")

func _ready() -> void:
	settings_manager = SettingsScript.new()
	settings_manager.call("load_settings")
	inventory_manager = InventoryScript.new()
	inventory_manager.load_game()
	room_index = clampi(inventory_manager.room_index, 0, ROOM_NAMES.size() - 1)
	altar_used = inventory_manager.altar_used
	_build_player()
	_build_companion_textures()
	_init_hostile_creatures()
	hostile_atlas = load("res://assets/sprites/deadonion_hostile_atlas.svg") as Texture2D
	boss_atlas = load("res://assets/sprites/deadonion_boss_atlas.svg") as Texture2D
	root_boss_atlas = ROOT_BOSS_ATLAS
	mirror_boss_atlas = MIRROR_BOSS_ATLAS
	eclipse_boss_atlas = ECLIPSE_BOSS_ATLAS
	secret_boss_atlases = [CROWNROOT_SECRET_ATLAS, GLASS_CHOIR_SECRET_ATLAS, NULLSTAR_SECRET_ATLAS]
	ending_gallery_textures = [ENDING_ROOT_ART, ENDING_GLASS_ART, ENDING_NULL_ART, ENDING_FOURTH_ART, ENDING_WITNESS_ART]
	ambience_audio = load("res://scripts/ambience_audio.gd").new()
	add_child(ambience_audio)
	ambience_audio.call("set_room_theme", room_index)
	if room_index == 21:
		ambience_audio.call("play_secret_gallery_theme", 4)
	ambience_audio.call("set_sixth_light", room_index == 14)
	ambience_audio.call("set_secret_harmony", inventory_manager.has_quest_flag("root_hollow_fivefold_solved"))
	ambience_audio.call("set_final_harmony", inventory_manager.has_quest_flag("root_observatory_concordance"))
	ambience_audio.call("set_ending_harmony", inventory_manager.has_quest_flag("rootbound_ending_complete"))
	ambience_audio.call("set_ending_variant", "secret" if inventory_manager.has_quest_flag("ending_secret") else ("release" if inventory_manager.has_quest_flag("ending_release") else "dawn"))
	gallery_progress = int(inventory_manager.puzzle_states.get("echo_gallery", 0))
	archive_progress = int(inventory_manager.puzzle_states.get("rain_archive", 0))
	player.global_position = Vector2(320, 82) if room_index == 0 else (Vector2(110, 300) if room_index == 2 or room_index == 5 or room_index == 6 or room_index == 7 or room_index == 8 or room_index == 9 or room_index == 10 or room_index == 11 or room_index == 12 or room_index == 13 or room_index == 14 or room_index == 15 or room_index == 16 or room_index == 17 else Vector2(320, 300))
	_build_camera()
	_build_hud()
	_init_creatures()
	player.equipment_speed_bonus = inventory_manager.movement_bonus()
	inventory_manager.record_event("room_seen_" + str(room_index), "Entered " + ROOM_NAMES[room_index] + ".")
	_record_bestiary_room_discovery()
	for item_id in inventory_manager.items:
		inventory_manager.record_event("relic_" + item_id, "Recovered: " + inventory_manager.item_name(item_id) + ".")
	if altar_used:
		inventory_manager.record_event("altar_awakened", "The forgotten altar has already answered.")
	for chest_id in inventory_manager.opened_chests:
		inventory_manager.record_event("chest_" + str(chest_id), "Previously opened chest: " + str(chest_id) + ".")
	if room_index == 2:
		inventory_manager.record_event("secret_room_found", "The Veiled Reliquary is now part of your map.")
	if room_index == 5:
		inventory_manager.record_event("silent_conservatory_found", "The Silent Conservatory was found beyond the hidden reflection.")
	if room_index == 6:
		inventory_manager.record_event("root_observatory_found", "The Rootbound Observatory was reached through the Fivefold Concordance.")
	if room_index == 7:
		inventory_manager.record_event("first_dawn_vault_found", "The First Dawn Vault opened behind the Starroot Lens and the five companions' joined light.")
	if room_index == 10:
		inventory_manager.record_event("afterglow_room_found", "The Afterglow Chamber opened only after the first ending was written.")
	if room_index >= 11 and room_index <= 13:
		inventory_manager.mark_ngplus_room_found(room_index)
		inventory_manager.record_event("ngplus_room_seen_" + str(room_index), "New Game+ secret chamber discovered: " + ROOM_NAMES[room_index] + ".")
	elif room_index == 14:
		inventory_manager.record_event("sixth_light_sanctum_found", "The Sixth Light Sanctum opened beyond the resolved Guardian.")
	_update_inventory_ui()
	_update_journal_ui()
	_build_start_menu()
	if not get_viewport().size_changed.is_connected(_apply_desktop_ui_layout):
		get_viewport().size_changed.connect(_apply_desktop_ui_layout)
	player.set_physics_process(false)
	queue_redraw()

func _build_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load("res://scripts/player.gd"))
	player.name = "Wanderer"
	player.position = Vector2(ROOM_SIZE.x * 0.5, ROOM_SIZE.y * 0.62)
	add_child(player)
	var body_shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 7.0
	capsule.height = 22.0
	body_shape.shape = capsule
	player.add_child(body_shape)

func _build_camera() -> void:
	var camera := Camera2D.new()
	arena_boss_camera = camera
	arena_boss_camera_zoom_base = camera.zoom
	camera.name = "FollowCamera"
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(ROOM_SIZE.x)
	camera.limit_bottom = int(ROOM_SIZE.y)
	camera.limit_smoothed = true
	player.add_child(camera)
	camera.make_current()

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	var hud := Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(hud)
	combat_health_label = Label.new()
	combat_health_label.position = Vector2(12, 70)
	combat_health_label.size = Vector2(180, 20)
	combat_health_label.add_theme_font_size_override("font_size", 10)
	combat_health_label.add_theme_color_override("font_color", Color("#e8b6c8"))
	hud.add_child(combat_health_label)
	message_label = Label.new()
	message_label.position = Vector2(110, 10)
	message_label.size = Vector2(270, 28)
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.add_theme_color_override("font_color", Color("#e4c9dc"))
	message_label.add_theme_color_override("font_shadow_color", Color("#100b18"))
	message_label.add_theme_constant_override("shadow_offset_x", 2)
	message_label.add_theme_constant_override("shadow_offset_y", 2)
	hud.add_child(message_label)
	inventory_label = Label.new()
	inventory_label.position = Vector2(12, 12)
	inventory_label.size = Vector2(190, 24)
	inventory_label.add_theme_color_override("font_color", Color("#e5c88d"))
	hud.add_child(inventory_label)
	interact_button = Button.new()
	interact_button.text = "E"
	interact_button.size = Vector2(58, 58)
	interact_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.position = Vector2(-82, -82)
	interact_button.add_theme_color_override("font_color", Color("#f0d8f0"))
	interact_button.add_theme_stylebox_override("normal", _button_style(Color("#35263f")))
	interact_button.add_theme_stylebox_override("pressed", _button_style(Color("#78528a")))
	interact_button.pressed.connect(_try_interact)
	hud.add_child(interact_button)
	interact_button.visible = not _is_desktop_build()
	basic_attack_button = Button.new()
	basic_attack_button.name = "AndroidAttackButton"
	basic_attack_button.text = "ATK"
	basic_attack_button.size = Vector2(58, 58)
	basic_attack_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	basic_attack_button.position = Vector2(-150, -82)
	basic_attack_button.add_theme_color_override("font_color", Color("#ffe4c2"))
	basic_attack_button.add_theme_stylebox_override("normal", _button_style(Color("#4b2938")))
	basic_attack_button.add_theme_stylebox_override("pressed", _button_style(Color("#a65362")))
	basic_attack_button.pressed.connect(_perform_basic_attack)
	hud.add_child(basic_attack_button)
	basic_attack_button.visible = not _is_desktop_build()
	heavy_attack_button = Button.new()
	heavy_attack_button.name = "AndroidHeavyAttackButton"
	heavy_attack_button.text = "HEAVY"
	heavy_attack_button.size = Vector2(58, 58)
	heavy_attack_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	heavy_attack_button.position = Vector2(-220, -82)
	heavy_attack_button.add_theme_color_override("font_color", Color("#ffe4c2"))
	heavy_attack_button.add_theme_stylebox_override("normal", _button_style(Color("#57402e")))
	heavy_attack_button.add_theme_stylebox_override("pressed", _button_style(Color("#96704b")))
	heavy_attack_button.pressed.connect(_perform_heavy_attack)
	hud.add_child(heavy_attack_button)
	heavy_attack_button.visible = not _is_desktop_build()
	dodge_button = Button.new()
	dodge_button.name = "AndroidDodgeButton"
	dodge_button.text = "DODGE"
	dodge_button.size = Vector2(58, 58)
	dodge_button.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	dodge_button.position = Vector2(-82, -82)
	dodge_button.add_theme_color_override("font_color", Color("#d5e8f0"))
	dodge_button.add_theme_stylebox_override("normal", _button_style(Color("#2e4250")))
	dodge_button.add_theme_stylebox_override("pressed", _button_style(Color("#52778a")))
	dodge_button.pressed.connect(_perform_dodge)
	hud.add_child(dodge_button)
	dodge_button.visible = not _is_desktop_build()
	touch_controls = Control.new()
	touch_controls.name = "AndroidTouchControls"
	touch_controls.set_script(load("res://scripts/touch_controls.gd"))
	touch_controls.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	touch_controls.mouse_filter = Control.MOUSE_FILTER_IGNORE
	touch_controls.visible = not _is_desktop_build()
	hud.add_child(touch_controls)
	touch_controls.set("player_path", NodePath("../../../Wanderer"))
	if _is_desktop_build():
		pc_controls_label = Label.new()
		pc_controls_label.name = "PCControlsHint"
		pc_controls_label.position = Vector2(392, 8)
		pc_controls_label.size = Vector2(236, 28)
		pc_controls_label.text = "WASD MOVE · MOUSE AIM · F / LMB ATTACK · E INTERACT\nSPACE / RMB RELIC · I INVENTORY · J JOURNAL"
		pc_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pc_controls_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pc_controls_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pc_controls_label.add_theme_font_size_override("font_size", 7)
		pc_controls_label.add_theme_color_override("font_color", Color("#c8b9d1"))
		hud.add_child(pc_controls_label)
	inventory_toggle_button = Button.new()
	inventory_toggle_button.text = "I · BAG"
	inventory_toggle_button.position = Vector2(12, 38)
	inventory_toggle_button.size = Vector2(86, 28)
	inventory_toggle_button.add_theme_stylebox_override("normal", _button_style(Color("#35263f")))
	inventory_toggle_button.pressed.connect(_toggle_inventory)
	hud.add_child(inventory_toggle_button)
	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(12, 8)
	inventory_panel.size = Vector2(230, 254)
	inventory_panel.visible = false
	inventory_panel.add_theme_stylebox_override("panel", _desktop_panel_style(Color("#100d18")) if _is_desktop_build() else _button_style(Color("#17121f")))
	hud.add_child(inventory_panel)
	var inventory_scroll := ScrollContainer.new()
	inventory_scroll.name = "InventoryPanelScroll" if _is_desktop_build() else "InventoryPanelContent"
	inventory_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	inventory_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	inventory_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if _is_desktop_build() else ScrollContainer.SCROLL_MODE_DISABLED
	inventory_panel.add_child(inventory_scroll)
	var inventory_box := VBoxContainer.new()
	inventory_box.add_theme_constant_override("separation", 3)
	inventory_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	inventory_scroll.add_child(inventory_box)
	var title := Label.new()
	title.text = "SATCHEL · 6 SLOTS"
	title.add_theme_color_override("font_color", Color("#d8b9dc"))
	inventory_box.add_child(title)
	for slot_index in range(InventoryScript.MAX_SLOTS):
		var slot_button := Button.new()
		slot_button.custom_minimum_size = Vector2(204, 19)
		slot_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		slot_button.add_theme_font_size_override("font_size", 12)
		slot_button.add_theme_stylebox_override("normal", _button_style(Color("#282033")))
		slot_button.pressed.connect(_select_inventory_slot.bind(slot_index))
		inventory_box.add_child(slot_button)
		inventory_slot_buttons.append(slot_button)
	inventory_description = Label.new()
	inventory_description.custom_minimum_size = Vector2(204, 34)
	inventory_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_description.add_theme_font_size_override("font_size", 11)
	inventory_description.add_theme_color_override("font_color", Color("#d5c4d5"))
	inventory_box.add_child(inventory_description)
	var equipment_row := HBoxContainer.new()
	equipment_row.add_theme_constant_override("separation", 4)
	inventory_box.add_child(equipment_row)
	equip_button = Button.new()
	equip_button.text = "EQUIP"
	equip_button.custom_minimum_size = Vector2(120, 23)
	equip_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	equip_button.add_theme_font_size_override("font_size", 11)
	equip_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	equip_button.pressed.connect(_equip_selected)
	equipment_row.add_child(equip_button)
	drop_button = Button.new()
	drop_button.text = "DROP"
	drop_button.custom_minimum_size = Vector2(70, 23)
	drop_button.add_theme_font_size_override("font_size", 11)
	drop_button.add_theme_stylebox_override("normal", _button_style(Color("#4a3036")))
	drop_button.pressed.connect(_drop_selected)
	equipment_row.add_child(drop_button)
	var save_row := HBoxContainer.new()
	save_row.add_theme_constant_override("separation", 4)
	inventory_box.add_child(save_row)
	for slot_number in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
		var save_button := Button.new()
		save_button.text = "SAVE %d" % slot_number
		save_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		save_button.add_theme_font_size_override("font_size", 10)
		save_button.add_theme_stylebox_override("normal", _button_style(Color("#30263d")))
		save_button.pressed.connect(_switch_save_slot.bind(slot_number))
		save_row.add_child(save_button)
		save_slot_buttons.append(save_button)
	ability_button = Button.new()
	ability_button.text = "Q · RELIC"
	ability_button.position = Vector2(530, 40) if _is_desktop_build() else Vector2(382, 38)
	ability_button.size = Vector2(98, 25) if _is_desktop_build() else Vector2(86, 27)
	ability_button.add_theme_font_size_override("font_size", 10)
	ability_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	ability_button.pressed.connect(_activate_ability)
	hud.add_child(ability_button)
	journal_button = Button.new()
	journal_button.text = "J · JOURNAL"
	journal_button.position = Vector2(530, 70) if _is_desktop_build() else Vector2(382, 102)
	journal_button.size = Vector2(98, 25) if _is_desktop_build() else Vector2(86, 27)
	journal_button.add_theme_font_size_override("font_size", 10)
	journal_button.add_theme_stylebox_override("normal", _button_style(Color("#302c40")))
	journal_button.pressed.connect(_toggle_journal)
	hud.add_child(journal_button)
	ngplus_journal_button = Button.new()
	ngplus_journal_button.text = "NG+ TASKS"
	ngplus_journal_button.position = Vector2(530, 100) if _is_desktop_build() else Vector2(382, 166)
	ngplus_journal_button.size = Vector2(98, 25) if _is_desktop_build() else Vector2(86, 27)
	ngplus_journal_button.add_theme_font_size_override("font_size", 8)
	ngplus_journal_button.add_theme_stylebox_override("normal", _button_style(Color("#40364b")))
	ngplus_journal_button.pressed.connect(_toggle_ngplus_journal)
	ngplus_journal_button.visible = false
	hud.add_child(ngplus_journal_button)
	ending_gallery_button = Button.new()
	ending_gallery_button.text = "ENDINGS"
	ending_gallery_button.position = Vector2(530, 130) if _is_desktop_build() else Vector2(382, 198)
	ending_gallery_button.size = Vector2(98, 25) if _is_desktop_build() else Vector2(86, 27)
	ending_gallery_button.add_theme_font_size_override("font_size", 9)
	ending_gallery_button.add_theme_stylebox_override("normal", _button_style(Color("#493d50")))
	ending_gallery_button.pressed.connect(_open_ending_gallery)
	hud.add_child(ending_gallery_button)
	journal_panel = PanelContainer.new()
	journal_panel.position = Vector2(246, 18)
	journal_panel.size = Vector2(222, 330)
	journal_panel.visible = false
	journal_panel.add_theme_stylebox_override("panel", _desktop_panel_style(Color("#100d18")) if _is_desktop_build() else _button_style(Color("#17121f")))
	hud.add_child(journal_panel)
	var journal_panel_scroll := ScrollContainer.new()
	journal_panel_scroll.name = "JournalPanelScroll" if _is_desktop_build() else "JournalPanelContent"
	journal_panel_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_panel_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	journal_panel_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	journal_panel_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if _is_desktop_build() else ScrollContainer.SCROLL_MODE_DISABLED
	journal_panel.add_child(journal_panel_scroll)
	var journal_box := VBoxContainer.new()
	journal_box.add_theme_constant_override("separation", 3)
	journal_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	journal_panel_scroll.add_child(journal_box)
	journal_bestiary_button = Button.new()
	journal_bestiary_button.text = "FIELD NOTES · BESTIARY"
	journal_bestiary_button.custom_minimum_size = Vector2(204, 20)
	journal_bestiary_button.add_theme_font_size_override("font_size", 8)
	journal_bestiary_button.add_theme_stylebox_override("normal", _button_style(Color("#40334b")))
	journal_bestiary_button.pressed.connect(_toggle_bestiary_journal)
	journal_box.add_child(journal_bestiary_button)
	var bestiary_tools := HBoxContainer.new()
	bestiary_tools.add_theme_constant_override("separation", 4)
	journal_box.add_child(bestiary_tools)
	journal_bestiary_filter_button = Button.new()
	journal_bestiary_filter_button.text = "ALL RECORDS · FILTER"
	journal_bestiary_filter_button.custom_minimum_size = Vector2(126, 20)
	journal_bestiary_filter_button.add_theme_font_size_override("font_size", 7)
	journal_bestiary_filter_button.pressed.connect(_cycle_bestiary_filter)
	bestiary_tools.add_child(journal_bestiary_filter_button)
	journal_bestiary_lore_button = Button.new()
	journal_bestiary_lore_button.text = "SEALED PAGES"
	journal_bestiary_lore_button.custom_minimum_size = Vector2(74, 20)
	journal_bestiary_lore_button.add_theme_font_size_override("font_size", 7)
	journal_bestiary_lore_button.pressed.connect(_toggle_bestiary_lore_pages)
	bestiary_tools.add_child(journal_bestiary_lore_button)
	journal_bestiary_card = HBoxContainer.new()
	journal_bestiary_card.add_theme_constant_override("separation", 6)
	journal_box.add_child(journal_bestiary_card)
	journal_bestiary_portrait = TextureRect.new()
	journal_bestiary_portrait.custom_minimum_size = Vector2(64, 64)
	journal_bestiary_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	journal_bestiary_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	journal_bestiary_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	journal_bestiary_card.add_child(journal_bestiary_portrait)
	var bestiary_card_info := VBoxContainer.new()
	bestiary_card_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bestiary_card_info.add_theme_constant_override("separation", 3)
	journal_bestiary_card.add_child(bestiary_card_info)
	journal_bestiary_title = Label.new()
	journal_bestiary_title.custom_minimum_size = Vector2(128, 34)
	journal_bestiary_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_bestiary_title.add_theme_font_size_override("font_size", 9)
	journal_bestiary_title.add_theme_color_override("font_color", Color("#e8d0b1"))
	bestiary_card_info.add_child(journal_bestiary_title)
	var bestiary_nav := HBoxContainer.new()
	bestiary_nav.add_theme_constant_override("separation", 4)
	bestiary_card_info.add_child(bestiary_nav)
	journal_bestiary_previous_button = Button.new()
	journal_bestiary_previous_button.text = "◀"
	journal_bestiary_previous_button.custom_minimum_size = Vector2(44, 22)
	journal_bestiary_previous_button.add_theme_font_size_override("font_size", 9)
	journal_bestiary_previous_button.pressed.connect(_step_bestiary_selection.bind(-1))
	bestiary_nav.add_child(journal_bestiary_previous_button)
	journal_bestiary_next_button = Button.new()
	journal_bestiary_next_button.text = "▶"
	journal_bestiary_next_button.custom_minimum_size = Vector2(44, 22)
	journal_bestiary_next_button.add_theme_font_size_override("font_size", 9)
	journal_bestiary_next_button.pressed.connect(_step_bestiary_selection.bind(1))
	bestiary_nav.add_child(journal_bestiary_next_button)
	journal_scroll = ScrollContainer.new()
	journal_scroll.custom_minimum_size = Vector2(204, 205)
	journal_box.add_child(journal_scroll)
	journal_text = Label.new()
	journal_text.custom_minimum_size = Vector2(198, 360)
	journal_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	journal_text.add_theme_font_size_override("font_size", 9)
	journal_text.add_theme_color_override("font_color", Color("#e1d0df"))
	journal_scroll.add_child(journal_text)
	var memory_review_data := [
		["hidden_memory_wisp", "REVIEW · CANDLE WISP"],
		["hidden_memory_moth", "REVIEW · HUSH MOTH"],
		["hidden_memory_rootkeeper", "REVIEW · ROOTKEEPER"]
	]
	for memory in memory_review_data:
		var review_button := Button.new()
		review_button.text = str(memory[1])
		review_button.custom_minimum_size = Vector2(204, 20)
		review_button.add_theme_font_size_override("font_size", 8)
		review_button.add_theme_stylebox_override("normal", _button_style(Color("#30263d")))
		review_button.visible = false
		review_button.pressed.connect(_replay_memory.bind(str(memory[0])))
		journal_box.add_child(review_button)
		journal_memory_buttons.append(review_button)
	ability_cycle_button = Button.new()
	ability_cycle_button.text = "NEXT RELIC"
	ability_cycle_button.position = Vector2(382, 70)
	ability_cycle_button.size = Vector2(86, 27)
	ability_cycle_button.add_theme_font_size_override("font_size", 9)
	ability_cycle_button.add_theme_stylebox_override("normal", _button_style(Color("#3d394c")))
	ability_cycle_button.pressed.connect(_cycle_equipped_ability)
	hud.add_child(ability_cycle_button)
	dialogue_panel = PanelContainer.new()
	dialogue_panel.position = Vector2(64, 145)
	dialogue_panel.size = Vector2(352, 144)
	dialogue_panel.visible = false
	dialogue_panel.add_theme_stylebox_override("panel", _button_style(Color("#171321")))
	hud.add_child(dialogue_panel)
	var dialogue_box := VBoxContainer.new()
	dialogue_box.add_theme_constant_override("separation", 5)
	dialogue_panel.add_child(dialogue_box)
	dialogue_text = Label.new()
	dialogue_text.custom_minimum_size = Vector2(328, 82)
	dialogue_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_text.add_theme_font_size_override("font_size", 10)
	dialogue_text.add_theme_color_override("font_color", Color("#ead9e8"))
	dialogue_box.add_child(dialogue_text)
	var choice_row := HBoxContainer.new()
	choice_row.add_theme_constant_override("separation", 4)
	dialogue_box.add_child(choice_row)
	for choice_index in range(3):
		var choice_button := Button.new()
		choice_button.custom_minimum_size = Vector2(104, 25)
		choice_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		choice_button.add_theme_font_size_override("font_size", 9)
		choice_button.add_theme_stylebox_override("normal", _button_style(Color("#382a43")))
		if choice_index < 2:
			choice_button.pressed.connect(_choose_dialogue.bind(choice_index))
		else:
			choice_button.pressed.connect(_choose_dialogue.bind(2))
		choice_row.add_child(choice_button)
		dialogue_choice_buttons.append(choice_button)
	postgame_button = Button.new()
	postgame_button.text = "POSTGAME"
	postgame_button.position = Vector2(382, 134)
	postgame_button.size = Vector2(86, 27)
	postgame_button.add_theme_font_size_override("font_size", 9)
	postgame_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	postgame_button.pressed.connect(_open_postgame_menu)
	postgame_button.visible = false
	hud.add_child(postgame_button)
	postgame_panel = PanelContainer.new()
	postgame_panel.position = Vector2(26, 10)
	postgame_panel.size = Vector2(428, 340)
	postgame_panel.visible = false
	postgame_panel.z_index = 30
	postgame_panel.add_theme_stylebox_override("panel", _button_style(Color("#15111f")))
	hud.add_child(postgame_panel)
	var postgame_box := VBoxContainer.new()
	postgame_box.add_theme_constant_override("separation", 5)
	postgame_panel.add_child(postgame_box)
	var postgame_heading := Label.new()
	postgame_heading.text = "DEADONION · MAIN MENU"
	postgame_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	postgame_heading.add_theme_color_override("font_color", Color("#ead6b8"))
	postgame_box.add_child(postgame_heading)
	postgame_text = Label.new()
	postgame_text.custom_minimum_size = Vector2(390, 126)
	postgame_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	postgame_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	postgame_text.add_theme_font_size_override("font_size", 9)
	postgame_text.add_theme_color_override("font_color", Color("#d9cde0"))
	postgame_box.add_child(postgame_text)
	var postgame_grid := GridContainer.new()
	postgame_grid.columns = 2
	postgame_grid.add_theme_constant_override("h_separation", 5)
	postgame_grid.add_theme_constant_override("v_separation", 4)
	postgame_box.add_child(postgame_grid)
	for action_index in range(8):
		var action_button := Button.new()
		action_button.custom_minimum_size = Vector2(192, 22)
		action_button.add_theme_font_size_override("font_size", 9)
		action_button.add_theme_stylebox_override("normal", _button_style(Color("#30263d")))
		action_button.pressed.connect(_postgame_action.bind(action_index))
		postgame_grid.add_child(action_button)
		postgame_action_buttons.append(action_button)
	_build_ending_gallery_ui(hud)

func _build_ending_gallery_ui(hud: Control) -> void:
	ending_gallery_panel = PanelContainer.new()
	ending_gallery_panel.position = Vector2(58, 22)
	ending_gallery_panel.size = Vector2(524, 316)
	ending_gallery_panel.visible = false
	ending_gallery_panel.z_index = 45
	ending_gallery_panel.add_theme_stylebox_override("panel", _button_style(Color("#15111f")))
	hud.add_child(ending_gallery_panel)
	var gallery_box := VBoxContainer.new()
	gallery_box.add_theme_constant_override("separation", 5)
	ending_gallery_panel.add_child(gallery_box)
	var heading := Label.new()
	heading.text = "THE LAST PAGES · FIVE REMEMBRANCES"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("#ead6b8"))
	gallery_box.add_child(heading)
	var preview_row := HBoxContainer.new()
	preview_row.add_theme_constant_override("separation", 8)
	gallery_box.add_child(preview_row)
	ending_gallery_image = TextureRect.new()
	ending_gallery_image.custom_minimum_size = Vector2(248, 140)
	ending_gallery_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ending_gallery_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ending_gallery_image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview_row.add_child(ending_gallery_image)
	var details := VBoxContainer.new()
	details.custom_minimum_size = Vector2(238, 140)
	details.add_theme_constant_override("separation", 5)
	preview_row.add_child(details)
	ending_gallery_title = Label.new()
	ending_gallery_title.add_theme_font_size_override("font_size", 12)
	ending_gallery_title.add_theme_color_override("font_color", Color("#d9c4e8"))
	details.add_child(ending_gallery_title)
	ending_gallery_description = Label.new()
	ending_gallery_description.custom_minimum_size = Vector2(232, 82)
	ending_gallery_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ending_gallery_description.add_theme_font_size_override("font_size", 9)
	ending_gallery_description.add_theme_color_override("font_color", Color("#d9cde0"))
	details.add_child(ending_gallery_description)
	ending_gallery_status = Label.new()
	ending_gallery_status.add_theme_font_size_override("font_size", 9)
	ending_gallery_status.add_theme_color_override("font_color", Color("#d6bd8b"))
	details.add_child(ending_gallery_status)
	var selection_grid := GridContainer.new()
	selection_grid.columns = 5
	selection_grid.add_theme_constant_override("h_separation", 4)
	gallery_box.add_child(selection_grid)
	var ending_labels := ["ROOT", "MIRROR", "STAR", "FOURTH", "WITNESS"]
	for index in range(5):
		var ending_button := Button.new()
		ending_button.text = ending_labels[index]
		ending_button.custom_minimum_size = Vector2(98, 28)
		ending_button.add_theme_font_size_override("font_size", 8)
		ending_button.add_theme_stylebox_override("normal", _button_style(Color("#30263d")))
		ending_button.pressed.connect(_select_secret_ending.bind(index))
		selection_grid.add_child(ending_button)
		ending_gallery_buttons.append(ending_button)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 6)
	gallery_box.add_child(action_row)
	ending_gallery_replay_button = Button.new()
	ending_gallery_replay_button.text = "REPLAY SCENE · PLAY THEME"
	ending_gallery_replay_button.custom_minimum_size = Vector2(250, 28)
	ending_gallery_replay_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ending_gallery_replay_button.add_theme_font_size_override("font_size", 9)
	ending_gallery_replay_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	ending_gallery_replay_button.pressed.connect(_replay_secret_ending)
	action_row.add_child(ending_gallery_replay_button)
	var close_button := Button.new()
	close_button.text = "CLOSE"
	close_button.custom_minimum_size = Vector2(92, 28)
	close_button.add_theme_font_size_override("font_size", 9)
	close_button.add_theme_stylebox_override("normal", _button_style(Color("#3a303d")))
	close_button.pressed.connect(_close_ending_gallery)
	action_row.add_child(close_button)

func _build_start_menu() -> void:
	startup_layer = CanvasLayer.new()
	startup_layer.layer = 50
	add_child(startup_layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	startup_layer.add_child(root)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color("#090711")
	root.add_child(shade)
	startup_panel = PanelContainer.new()
	startup_panel.position = Vector2(8, 8)
	startup_panel.size = Vector2(464, 276)
	startup_panel.add_theme_stylebox_override("panel", _button_style(Color("#17121f")))
	root.add_child(startup_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	startup_panel.add_child(box)
	var heading := Label.new()
	heading.text = "DEADONION"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 18)
	heading.add_theme_color_override("font_color", Color("#ead6b8"))
	box.add_child(heading)
	var subtitle := Label.new()
	subtitle.text = "THE ROOTS REMEMBER · SELECT YOUR JOURNEY"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 9)
	subtitle.add_theme_color_override("font_color", Color("#b8a8c9"))
	box.add_child(subtitle)
	var slot_heading := Label.new()
	slot_heading.text = "SAVE SLOT"
	slot_heading.add_theme_color_override("font_color", Color("#d8b9dc"))
	box.add_child(slot_heading)
	var slot_row := HBoxContainer.new()
	slot_row.add_theme_constant_override("separation", 6)
	box.add_child(slot_row)
	for slot_number in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
		var slot_button := Button.new()
		slot_button.text = "SLOT %d" % slot_number
		slot_button.custom_minimum_size = Vector2(120, 26)
		slot_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slot_button.add_theme_font_size_override("font_size", 10)
		slot_button.add_theme_stylebox_override("normal", _button_style(Color("#30263d")))
		slot_button.pressed.connect(_select_startup_slot.bind(slot_number))
		slot_row.add_child(slot_button)
		startup_slot_buttons.append(slot_button)
	startup_status_label = Label.new()
	startup_status_label.custom_minimum_size = Vector2(440, 36)
	startup_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	startup_status_label.add_theme_font_size_override("font_size", 9)
	startup_status_label.add_theme_color_override("font_color", Color("#d9cde0"))
	box.add_child(startup_status_label)
	startup_continue_button = Button.new()
	startup_continue_button.text = "CONTINUE"
	startup_continue_button.custom_minimum_size = Vector2(390, 24)
	startup_continue_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	startup_continue_button.pressed.connect(_startup_continue)
	box.add_child(startup_continue_button)
	startup_new_game_button = Button.new()
	startup_new_game_button.text = "NEW GAME"
	startup_new_game_button.custom_minimum_size = Vector2(390, 24)
	startup_new_game_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	startup_new_game_button.pressed.connect(_startup_new_game)
	box.add_child(startup_new_game_button)
	startup_ngplus_button = Button.new()
	startup_ngplus_button.text = "NEW GAME+"
	startup_ngplus_button.custom_minimum_size = Vector2(390, 24)
	startup_ngplus_button.add_theme_stylebox_override("normal", _button_style(Color("#59496a")))
	startup_ngplus_button.pressed.connect(_startup_new_game_plus)
	box.add_child(startup_ngplus_button)
	bestiary_gallery_button = Button.new()
	bestiary_gallery_button.text = "DEADONION · THE LIVING MUSEUM"
	bestiary_gallery_button.custom_minimum_size = Vector2(390, 24)
	bestiary_gallery_button.add_theme_stylebox_override("normal", _button_style(Color("#51405f")))
	bestiary_gallery_button.pressed.connect(_open_bestiary_gallery)
	box.add_child(bestiary_gallery_button)
	var options_button := Button.new()
	options_button.text = "OPTIONS · GRAPHICS / PC CONTROLS"
	options_button.custom_minimum_size = Vector2(390, 22)
	options_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	options_button.pressed.connect(_open_settings)
	box.add_child(options_button)
	_build_bestiary_gallery(root)
	_build_settings_panel()
	_refresh_start_menu()
	_apply_desktop_ui_layout()

func _apply_desktop_ui_layout() -> void:
	if not _is_desktop_build():
		return
	var viewport_size := get_viewport_rect().size
	var safe_width := maxf(1.0, viewport_size.x - 24.0)
	var safe_height := maxf(1.0, viewport_size.y - 24.0)
	startup_panel.size = Vector2(minf(464.0, safe_width), minf(296.0, safe_height))
	startup_panel.position = (viewport_size - startup_panel.size) * 0.5
	settings_panel.size = Vector2(minf(592.0, safe_width), minf(340.0, safe_height))
	settings_panel.position = (viewport_size - settings_panel.size) * 0.5
	if is_instance_valid(bestiary_gallery_panel):
		bestiary_gallery_panel.size = Vector2(minf(524.0, safe_width), minf(316.0, safe_height))
		bestiary_gallery_panel.position = (viewport_size - bestiary_gallery_panel.size) * 0.5
	var rail_width := minf(100.0, maxf(76.0, safe_width * 0.18))
	var rail_x := viewport_size.x - rail_width - 14.0
	inventory_label.position = Vector2(14, 10)
	inventory_label.size = Vector2(minf(210.0, maxf(150.0, rail_x - 302.0)), 26)
	inventory_label.add_theme_font_size_override("font_size", 12)
	message_label.position = Vector2(inventory_label.position.x + inventory_label.size.x + 12.0, 8)
	message_label.size = Vector2(maxf(120.0, rail_x - message_label.position.x - 12.0), 34)
	message_label.add_theme_font_size_override("font_size", 10)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	combat_health_label.position = Vector2(14, 78)
	combat_health_label.size = Vector2(minf(200.0, safe_width * 0.42), 22)
	combat_health_label.add_theme_font_size_override("font_size", 12)
	inventory_toggle_button.position = Vector2(14, 42)
	inventory_toggle_button.size = Vector2(minf(104.0, safe_width * 0.22), 29)
	inventory_toggle_button.add_theme_font_size_override("font_size", 11)
	ability_button.position = Vector2(rail_x, 12)
	ability_button.size = Vector2(rail_width, 27)
	ability_button.add_theme_font_size_override("font_size", 11)
	journal_button.position = Vector2(rail_x, 43)
	journal_button.size = Vector2(rail_width, 27)
	journal_button.add_theme_font_size_override("font_size", 10)
	ngplus_journal_button.position = Vector2(rail_x, 74)
	ngplus_journal_button.size = Vector2(rail_width, 27)
	ngplus_journal_button.add_theme_font_size_override("font_size", 9)
	ending_gallery_button.position = Vector2(rail_x, 105)
	ending_gallery_button.size = Vector2(rail_width, 27)
	ending_gallery_button.add_theme_font_size_override("font_size", 10)
	ability_cycle_button.position = Vector2(rail_x, 136)
	ability_cycle_button.size = Vector2(rail_width, 27)
	ability_cycle_button.add_theme_font_size_override("font_size", 10)
	postgame_button.position = Vector2(rail_x, 167)
	postgame_button.size = Vector2(rail_width, 27)
	postgame_button.add_theme_font_size_override("font_size", 10)
	var inventory_width := minf(276.0, maxf(184.0, safe_width * 0.38))
	var inventory_height := minf(272.0, maxf(148.0, safe_height * 0.76))
	inventory_panel.size = Vector2(minf(inventory_width, safe_width), minf(inventory_height, safe_height))
	inventory_panel.position = Vector2(14.0, clampf(104.0, 12.0, maxf(12.0, viewport_size.y - inventory_panel.size.y - 12.0)))
	var journal_width := minf(380.0, maxf(220.0, safe_width * 0.58))
	var journal_height := minf(328.0, maxf(176.0, safe_height * 0.92))
	journal_panel.size = Vector2(minf(journal_width, safe_width), minf(journal_height, safe_height))
	journal_panel.position = Vector2((viewport_size.x - journal_panel.size.x) * 0.5, (viewport_size.y - journal_panel.size.y) * 0.5)
	for panel in [inventory_panel, journal_panel]:
		panel.add_theme_stylebox_override("panel", _desktop_panel_style(Color("#100d18")))
		var content_width := maxf(132.0, panel.size.x - 28.0)
		for child_node in panel.find_children("*", "Control", true, false):
			var child := child_node as Control
			if child != null and child.custom_minimum_size.x > content_width:
				child.custom_minimum_size.x = content_width
		for button_node in panel.find_children("*", "Button", true, false):
			var panel_button := button_node as Button
			if panel_button != null:
				_apply_desktop_button_skin(panel_button)
	for button_node in find_children("*", "Button", true, false):
		var desktop_button := button_node as Button
		if desktop_button != null:
			_apply_desktop_button_skin(desktop_button)
	dialogue_panel.size = Vector2(minf(480.0, safe_width), 150)
	dialogue_panel.position = Vector2((viewport_size.x - dialogue_panel.size.x) * 0.5, viewport_size.y - dialogue_panel.size.y - 14.0)
	postgame_panel.size = Vector2(minf(460.0, safe_width), minf(324.0, safe_height))
	postgame_panel.position = (viewport_size - postgame_panel.size) * 0.5
	if is_instance_valid(ending_gallery_panel):
		ending_gallery_panel.position = (viewport_size - ending_gallery_panel.size) * 0.5
	if is_instance_valid(pc_controls_label):
		pc_controls_label.position = Vector2(130, viewport_size.y - 32.0)
		pc_controls_label.size = Vector2(viewport_size.x - 144.0, 26)
		pc_controls_label.text = "WASD MOVE · MOUSE AIM · F / LMB ATTACK · E INTERACT\nSPACE / RMB RELIC · I INVENTORY · J JOURNAL · ESC OPTIONS"
		pc_controls_label.add_theme_font_size_override("font_size", 8)
		pc_controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

func _build_settings_panel() -> void:
	settings_layer = CanvasLayer.new()
	settings_layer.layer = 60
	add_child(settings_layer)
	settings_root = Control.new()
	settings_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_root.visible = false
	settings_layer.add_child(settings_root)
	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.025, 0.018, 0.04, 0.94)
	settings_root.add_child(shade)
	settings_panel = PanelContainer.new()
	settings_panel.position = Vector2(24, 10) if _is_desktop_build() else Vector2(12, 10)
	settings_panel.size = Vector2(592, 340) if _is_desktop_build() else Vector2(616, 340)
	settings_panel.add_theme_stylebox_override("panel", _button_style(Color("#17121f")))
	settings_root.add_child(settings_panel)
	var settings_scroll := ScrollContainer.new()
	settings_scroll.name = "SettingsScroll"
	settings_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	settings_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	settings_panel.add_child(settings_scroll)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 3)
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	settings_scroll.add_child(box)
	var heading := Label.new()
	heading.text = "DEADONION · OPTIONS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color("#ead6b8"))
	box.add_child(heading)
	var quality_row := HBoxContainer.new()
	quality_row.add_theme_constant_override("separation", 8)
	box.add_child(quality_row)
	var quality_label := Label.new()
	quality_label.text = "GRAPHICS QUALITY"
	quality_label.custom_minimum_size = Vector2(150, 22)
	quality_label.add_theme_color_override("font_color", Color("#d8b9dc"))
	quality_row.add_child(quality_label)
	quality_selector = OptionButton.new()
	quality_selector.custom_minimum_size = Vector2(150, 22)
	quality_selector.add_item("LOW")
	quality_selector.add_item("MEDIUM")
	quality_selector.add_item("HIGH")
	quality_selector.item_selected.connect(_on_quality_selected)
	quality_row.add_child(quality_selector)
	var explanation := Label.new()
	explanation.text = "LOW reduces ambient density and redraw rate · MEDIUM is balanced · HIGH adds more background detail and glow."
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.add_theme_font_size_override("font_size", 8)
	explanation.add_theme_color_override("font_color", Color("#bcaec7"))
	box.add_child(explanation)
	settings_status_label = Label.new()
	settings_status_label.text = "Select a control, then press a new key. ESC cancels rebinding."
	settings_status_label.add_theme_font_size_override("font_size", 8)
	settings_status_label.add_theme_color_override("font_color", Color("#d9cde0"))
	box.add_child(settings_status_label)
	var control_heading := Label.new()
	control_heading.text = "PC CONTROLS · WASD MOVE · MOUSE AIM · SPACE RELIC · Q SWITCH RELIC"
	control_heading.add_theme_font_size_override("font_size", 9)
	control_heading.add_theme_color_override("font_color", Color("#e5c88d"))
	box.add_child(control_heading)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(columns)
	var left_column := VBoxContainer.new()
	left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_column.add_theme_constant_override("separation", 1)
	columns.add_child(left_column)
	var right_column := VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.add_theme_constant_override("separation", 1)
	columns.add_child(right_column)
	var left_actions: Array[String] = ["move_up", "move_left", "move_down", "move_right", "aim_up", "aim_left", "aim_down", "aim_right"]
	var right_actions: Array[String] = ["ability", "ability_cycle", "interact", "inventory_toggle", "journal_toggle", "drop_item", "pause", "fullscreen_toggle"]
	_add_settings_binding_rows(left_column, left_actions)
	_add_settings_binding_rows(right_column, right_actions)
	var close_button := Button.new()
	close_button.text = "CLOSE · ESC"
	close_button.custom_minimum_size = Vector2(0, 22)
	close_button.add_theme_stylebox_override("normal", _button_style(Color("#49334f")))
	close_button.pressed.connect(_close_settings)
	box.add_child(close_button)
	_refresh_settings_panel()

func _add_settings_binding_rows(parent: Control, actions: Array[String]) -> void:
	var action_labels := {
		"move_up": "MOVE UP", "move_left": "MOVE LEFT", "move_down": "MOVE DOWN", "move_right": "MOVE RIGHT",
		"aim_up": "AIM UP", "aim_left": "AIM LEFT", "aim_down": "AIM DOWN", "aim_right": "AIM RIGHT",
		"ability": "USE RELIC", "ability_cycle": "SWITCH RELIC", "interact": "INTERACT",
		"inventory_toggle": "INVENTORY", "journal_toggle": "JOURNAL", "drop_item": "DROP SELECTED",
		"pause": "OPTIONS / PAUSE", "fullscreen_toggle": "FULLSCREEN"
	}
	for action in actions:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 3)
		parent.add_child(row)
		var label := Label.new()
		label.text = str(action_labels.get(action, action.to_upper()))
		label.custom_minimum_size = Vector2(116, 20)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		label.add_theme_font_size_override("font_size", 8)
		label.add_theme_color_override("font_color", Color("#cfc2d7"))
		row.add_child(label)
		var key_button := Button.new()
		key_button.custom_minimum_size = Vector2(72, 20)
		key_button.add_theme_font_size_override("font_size", 8)
		key_button.add_theme_stylebox_override("normal", _button_style(Color("#30263d")))
		key_button.pressed.connect(_begin_key_rebind.bind(action))
		row.add_child(key_button)
		settings_binding_buttons[action] = key_button

func _refresh_settings_panel() -> void:
	if not is_instance_valid(settings_manager):
		return
	if is_instance_valid(quality_selector):
		var quality_names := ["LOW", "MEDIUM", "HIGH"]
		var selected_quality := str(settings_manager.get("quality"))
		quality_selector.select(maxi(0, quality_names.find(selected_quality)))
	for action in settings_binding_buttons.keys():
		var key_button := settings_binding_buttons[action] as Button
		if is_instance_valid(key_button):
			key_button.text = str(settings_manager.call("get_binding_label", str(action)))

func _on_quality_selected(index: int) -> void:
	var quality_names := ["LOW", "MEDIUM", "HIGH"]
	var quality_name: String = quality_names[clampi(index, 0, quality_names.size() - 1)]
	var saved := bool(settings_manager.call("set_quality", quality_name))
	settings_status_label.text = "GRAPHICS PRESET SAVED · " + quality_name if saved else "Could not save graphics settings."
	ambient_redraw_accumulator = 0.0
	queue_redraw()

func _begin_key_rebind(action: String) -> void:
	pending_rebind_action = action
	settings_status_label.text = "PRESS A NEW KEY FOR " + action.replace("_", " ").to_upper() + " · ESC CANCELS"

func _input(event: InputEvent) -> void:
	if _is_desktop_build() and event is InputEventMouseMotion:
		var hovered_control := get_viewport().gui_get_hovered_control()
		if hovered_control == null and is_instance_valid(player) and not (is_instance_valid(startup_layer) and startup_layer.visible) and not (is_instance_valid(settings_root) and settings_root.visible):
			var mouse_vector := get_global_mouse_position() - player.global_position
			if mouse_vector.length_squared() > 64.0:
				aim_direction = mouse_vector.normalized()
				player.facing = aim_direction
	if _is_desktop_build() and event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed and get_viewport().gui_get_hovered_control() == null and not (is_instance_valid(startup_layer) and startup_layer.visible) and not (is_instance_valid(settings_root) and settings_root.visible):
			if mouse_button.button_index == MOUSE_BUTTON_LEFT:
				_perform_basic_attack()
				get_viewport().set_input_as_handled()
				return
			elif mouse_button.button_index == MOUSE_BUTTON_RIGHT:
				_activate_ability()
				get_viewport().set_input_as_handled()
				return
	if pending_rebind_action.is_empty() or not is_instance_valid(settings_root) or not settings_root.visible:
		return
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if not key_event.pressed or key_event.echo:
		return
	key_rebind_event_consumed = true
	if key_event.keycode == KEY_ESCAPE:
		pending_rebind_action = ""
		settings_status_label.text = "KEY CHANGE CANCELLED."
		_refresh_settings_panel()
	elif key_event.keycode in [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]:
		settings_status_label.text = "Choose a regular key, not a modifier by itself."
	else:
		var chosen_key := int(key_event.physical_keycode)
		if chosen_key == 0:
			chosen_key = int(key_event.keycode)
		var action := pending_rebind_action
		var saved := bool(settings_manager.call("set_binding", action, chosen_key))
		pending_rebind_action = ""
		if saved:
			settings_status_label.text = "SAVED · " + action.replace("_", " ").to_upper()
		else:
			settings_status_label.text = "That key is already assigned or cannot be used. Choose another."
		_refresh_settings_panel()
	get_viewport().set_input_as_handled()

func _open_settings() -> void:
	if not is_instance_valid(settings_root) or settings_root.visible:
		return
	settings_previous_player_processing = is_instance_valid(player) and player.is_physics_processing()
	if is_instance_valid(player):
		player.set_physics_process(false)
	settings_root.visible = true
	pending_rebind_action = ""
	_refresh_settings_panel()

func _close_settings() -> void:
	if not is_instance_valid(settings_root):
		return
	settings_root.visible = false
	pending_rebind_action = ""
	if settings_previous_player_processing and is_instance_valid(player):
		player.set_physics_process(true)
	settings_previous_player_processing = false

func _toggle_fullscreen() -> void:
	if OS.has_feature("mobile") or OS.has_feature("web"):
		return
	var current_mode := DisplayServer.window_get_mode()
	var next_mode := DisplayServer.WINDOW_MODE_WINDOWED if current_mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(next_mode)

func _build_bestiary_gallery(parent: Control) -> void:
	bestiary_gallery_panel = PanelContainer.new()
	bestiary_gallery_panel.position = Vector2(8, 8)
	bestiary_gallery_panel.size = Vector2(464, 254)
	bestiary_gallery_panel.visible = false
	bestiary_gallery_panel.add_theme_stylebox_override("panel", _button_style(Color("#100d18")))
	parent.add_child(bestiary_gallery_panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 1)
	bestiary_gallery_panel.add_child(box)
	var heading := Label.new()
	heading.text = "DEADONION · THE LIVING MUSEUM"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 10)
	heading.add_theme_color_override("font_color", Color("#e8d4b8"))
	box.add_child(heading)
	bestiary_gallery_title = Label.new()
	bestiary_gallery_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	bestiary_gallery_title.add_theme_font_size_override("font_size", 8)
	bestiary_gallery_title.add_theme_color_override("font_color", Color("#d6b8dc"))
	box.add_child(bestiary_gallery_title)
	var halls := HBoxContainer.new()
	halls.add_theme_constant_override("separation", 3)
	box.add_child(halls)
	var hall_names := ["COMMON HALL", "BOSS WING", "SECRET WING", "CROWN ROOM"]
	for hall_index in range(hall_names.size()):
		var hall_button := Button.new()
		hall_button.text = hall_names[hall_index]
		hall_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hall_button.custom_minimum_size = Vector2(0, 16)
		hall_button.add_theme_font_size_override("font_size", 7)
		hall_button.pressed.connect(_museum_select_hall.bind(hall_index))
		halls.add_child(hall_button)
		museum_hall_buttons.append(hall_button)
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 8)
	box.add_child(content)
	museum_diorama = TextureRect.new()
	museum_diorama.custom_minimum_size = Vector2(170, 96)
	museum_diorama.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	museum_diorama.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	museum_diorama.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	museum_diorama.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	museum_diorama.mouse_filter = Control.MOUSE_FILTER_STOP
	museum_diorama.gui_input.connect(_on_museum_diorama_input)
	content.add_child(museum_diorama)
	bestiary_gallery_portrait = TextureRect.new()
	bestiary_gallery_portrait.custom_minimum_size = Vector2(88, 96)
	bestiary_gallery_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bestiary_gallery_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	bestiary_gallery_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bestiary_gallery_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	bestiary_gallery_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	content.add_child(bestiary_gallery_portrait)
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(150, 0)
	side.add_theme_constant_override("separation", 2)
	content.add_child(side)
	bestiary_gallery_details = Label.new()
	bestiary_gallery_details.custom_minimum_size = Vector2(146, 28)
	bestiary_gallery_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bestiary_gallery_details.add_theme_font_size_override("font_size", 8)
	bestiary_gallery_details.add_theme_color_override("font_color", Color("#cfc2d7"))
	side.add_child(bestiary_gallery_details)
	museum_trophy_icon = TextureRect.new()
	museum_trophy_icon.custom_minimum_size = Vector2(24, 16)
	museum_trophy_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	museum_trophy_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	museum_trophy_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	museum_trophy_icon.texture = load("res://assets/bestiary/museum_trophy.svg") as Texture2D
	side.add_child(museum_trophy_icon)
	museum_hall_status = Label.new()
	museum_hall_status.add_theme_font_size_override("font_size", 6)
	museum_hall_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	side.add_child(museum_hall_status)
	bestiary_gallery_status = Label.new()
	bestiary_gallery_status.add_theme_font_size_override("font_size", 6)
	bestiary_gallery_status.add_theme_color_override("font_color", Color("#d9bd8c"))
	side.add_child(bestiary_gallery_status)
	var zoom_label := Label.new()
	zoom_label.text = "PORTRAIT SCALE"
	zoom_label.add_theme_font_size_override("font_size", 6)
	side.add_child(zoom_label)
	bestiary_gallery_zoom = HSlider.new()
	bestiary_gallery_zoom.min_value = 0.75
	bestiary_gallery_zoom.max_value = 2.4
	bestiary_gallery_zoom.step = 0.05
	bestiary_gallery_zoom.custom_minimum_size = Vector2(0, 12)
	bestiary_gallery_zoom.value = 1.0
	bestiary_gallery_zoom.value_changed.connect(_set_bestiary_gallery_zoom)
	side.add_child(bestiary_gallery_zoom)
	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 3)
	box.add_child(nav)
	var previous_creature := Button.new()
	previous_creature.text = "◀ CREATURE"
	previous_creature.custom_minimum_size = Vector2(0, 17)
	previous_creature.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous_creature.pressed.connect(_gallery_previous_creature)
	nav.add_child(previous_creature)
	var previous_frame := Button.new()
	previous_frame.text = "PREV FRAME"
	previous_frame.custom_minimum_size = Vector2(0, 17)
	previous_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	previous_frame.pressed.connect(_gallery_previous_frame)
	nav.add_child(previous_frame)
	var next_frame := Button.new()
	next_frame.text = "NEXT FRAME"
	next_frame.custom_minimum_size = Vector2(0, 17)
	next_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_frame.pressed.connect(_gallery_next_frame)
	nav.add_child(next_frame)
	var next_creature := Button.new()
	next_creature.text = "CREATURE ▶"
	next_creature.custom_minimum_size = Vector2(0, 17)
	next_creature.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next_creature.pressed.connect(_gallery_next_creature)
	nav.add_child(next_creature)
	var history_row := HBoxContainer.new()
	history_row.add_theme_constant_override("separation", 3)
	box.add_child(history_row)
	var history_label := Label.new()
	history_label.text = "SLOT HISTORY:"
	history_label.add_theme_font_size_override("font_size", 7)
	history_row.add_child(history_label)
	for slot_number in range(1, InventoryScript.SAVE_SLOT_COUNT + 1):
		var history_button := Button.new()
		history_button.text = "SLOT %d" % slot_number
		history_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		history_button.custom_minimum_size = Vector2(0, 16)
		history_button.add_theme_font_size_override("font_size", 7)
		history_button.pressed.connect(_museum_select_history_slot.bind(slot_number))
		history_row.add_child(history_button)
		museum_history_buttons.append(history_button)
	museum_history_status = Label.new()
	museum_history_status.add_theme_font_size_override("font_size", 6)
	museum_history_status.add_theme_color_override("font_color", Color("#b7a9c5"))
	box.add_child(museum_history_status)
	var close := Button.new()
	close.text = "RETURN TO MAIN MENU"
	close.custom_minimum_size = Vector2(0, 16)
	close.pressed.connect(_close_bestiary_gallery)
	box.add_child(close)

func _open_bestiary_gallery() -> void:
	_sync_bestiary_trophies()
	_claim_bestiary_completion_reward()
	startup_panel.visible = false
	bestiary_gallery_panel.visible = true
	museum_history_slot = inventory_manager.save_slot
	museum_hall_index = 0
	bestiary_gallery_index = 0
	bestiary_gallery_frame = 0
	_update_bestiary_gallery(true)
	_update_museum_exhibition()
	museum_history_status.text = _museum_slot_summary(museum_history_slot)
	ambience_audio.call("play_sfx", "bestiary_gallery_open")

func _close_bestiary_gallery() -> void:
	if is_instance_valid(museum_scene_tween) and museum_scene_tween.is_running():
		museum_scene_tween.kill()
	bestiary_gallery_panel.visible = false
	startup_panel.visible = true
	_refresh_start_menu()

func _bestiary_gallery_ids() -> Array[String]:
	return ["hollowling", "thorn_stalker", "ash_wraith", "root_crowned", "mirror_abbess", "eclipse_seraph", "crownroot_warden", "glass_choir_matron", "nullstar_archon", "afterglow_guardian"]

func _bestiary_gallery_names() -> Array[String]:
	return ["HOLLOWLING", "THORN STALKER", "ASH WRAITH", "THE ROOT-CROWNED", "THE MIRROR ABBESS", "THE ECLIPSE SERAPH", "CROWNROOT WARDEN", "GLASS CHOIR MATRON", "NULLSTAR ARCHON", "AFTERGLOW GUARDIAN"]

func _bestiary_gallery_seen(index: int) -> bool:
	var flags := ["bestiary_seen_hollowling", "bestiary_seen_thorn", "bestiary_seen_wraith", "bestiary_seen_arena_15", "bestiary_seen_arena_16", "bestiary_seen_arena_17", "bestiary_seen_secret_18", "bestiary_seen_secret_19", "bestiary_seen_secret_20", "bestiary_seen_afterglow_guardian"]
	return inventory_manager.has_quest_flag(flags[clampi(index, 0, flags.size() - 1)])

func _bestiary_gallery_defeated(index: int) -> bool:
	var flags := [["enemy_defeated_hollowling_03", "enemy_defeated_hollowling_06"], ["enemy_defeated_thorn_stalker_04", "enemy_defeated_thorn_stalker_07"], ["enemy_defeated_ash_wraith_05", "enemy_defeated_ash_wraith_08"], ["arena_boss_15_complete"], ["arena_boss_16_complete"], ["arena_boss_17_complete"], ["secret_boss_18_complete"], ["secret_boss_19_complete"], ["secret_boss_20_complete"], ["ngplus_boss_complete"]]
	for flag in flags[clampi(index, 0, flags.size() - 1)]:
		if inventory_manager.has_quest_flag(str(flag)):
			return true
	return false

func _update_bestiary_gallery(animate_secret: bool = false) -> void:
	if not is_instance_valid(bestiary_gallery_portrait):
		return
	var ids := _bestiary_gallery_ids()
	var names := _bestiary_gallery_names()
	var index := clampi(bestiary_gallery_index, 0, ids.size() - 1)
	var seen := _bestiary_gallery_seen(index)
	var defeated := _bestiary_gallery_defeated(index)
	var rare := _museum_rare_record_unlocked(index)
	if museum_hall_index == 3 and inventory_manager.has_quest_flag("bestiary_complete_reward_unlocked"):
		bestiary_gallery_portrait.texture = load("res://assets/bestiary/museum_trophy.svg") as Texture2D
		bestiary_gallery_portrait.modulate = Color("#ffe6a5")
		bestiary_gallery_portrait.scale = Vector2.ONE * bestiary_gallery_zoom_value
		bestiary_gallery_title.text = "CROWN OF TEN NAMES · THE FINAL EXHIBIT"
		bestiary_gallery_details.text = "THE TEN REMEMBERED. A unique keepsake for discovering every creature across this save slot."
		bestiary_gallery_status.text = "FINAL EXHIBIT · 100% ARCHIVE"
		return
	var gallery_atlas := load("res://assets/bestiary/" + ids[index] + "_atlas.svg") as Texture2D
	var gallery_frame_texture := AtlasTexture.new()
	gallery_frame_texture.atlas = gallery_atlas
	gallery_frame_texture.region = Rect2(bestiary_gallery_frame * 64, 0, 64, 64)
	bestiary_gallery_portrait.texture = gallery_frame_texture
	bestiary_gallery_portrait.modulate = (Color("#ffe6a5") if rare else Color.WHITE) if seen else Color(0.16, 0.14, 0.20, 1.0)
	bestiary_gallery_portrait.scale = Vector2.ONE * bestiary_gallery_zoom_value
	bestiary_gallery_portrait.pivot_offset = Vector2(44, 48)
	var frame_names := ["PORTRAIT", "PHASE I", "PHASE II", "PHASE III", "ATTACK I", "ATTACK II"]
	bestiary_gallery_title.text = "%s  ·  %s" % [names[index], "ARCHIVE COMPLETE" if defeated else ("DISCOVERED" if seen else "UNIDENTIFIED")]
	bestiary_gallery_status.text = "PAGE %02d / 10  ·  %s  ·  FRAME %d / 6%s" % [index + 1, frame_names[bestiary_gallery_frame], bestiary_gallery_frame + 1, " · RARE" if rare else ""]
	var trophy_names := ["Crownroot Sigil", "Abbess Shard", "Seraph Star", "Warden Thorn", "Choir Prism", "Nullstar Seal", "Afterglow Crest"]
	if index >= 3 and _bestiary_gallery_defeated(index):
		bestiary_gallery_details.text = "TROPHY · " + trophy_names[index - 3] + "\nPermanent victory proof, saved to this slot." + ("\nHIDDEN ECHO: repeat-cycle memory recovered." if rare else "")
	elif seen:
		bestiary_gallery_details.text = "FIELD ARCHIVE · 6 illustrated frames.\nBrowse portrait, three forms and two attack previews.\n\n" + ("RARE ORIGIN ECHO RECOVERED." if rare else ("Rare origin recovered." if inventory_manager.has_quest_flag("bestiary_lore_" + ids[index]) else "Origin remains sealed until victory."))
	else:
		bestiary_gallery_details.text = "UNIDENTIFIED PRESENCE\nEncounter this creature to reveal its portrait and records."
	if animate_secret and index >= 6 and seen:
		bestiary_gallery_panel.scale = Vector2(0.94, 0.94)
		bestiary_gallery_panel.modulate = Color(0.65, 0.48, 0.78, 0.0)
		var reveal := create_tween()
		reveal.set_parallel(true)
		reveal.tween_property(bestiary_gallery_panel, "scale", Vector2.ONE, 0.48).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		reveal.tween_property(bestiary_gallery_panel, "modulate", Color.WHITE, 0.48)
		ambience_audio.call("play_sfx", "bestiary_gallery_secret")
	else:
		bestiary_gallery_panel.scale = Vector2.ONE
		bestiary_gallery_panel.modulate = Color.WHITE

func _museum_rare_record_unlocked(index: int) -> bool:
	if not _bestiary_gallery_defeated(index):
		return false
	if index < 3:
		var repeat_flags := [["enemy_defeated_hollowling_03", "enemy_defeated_hollowling_06"], ["enemy_defeated_thorn_stalker_04", "enemy_defeated_thorn_stalker_07"], ["enemy_defeated_ash_wraith_05", "enemy_defeated_ash_wraith_08"]]
		return inventory_manager.has_quest_flag(repeat_flags[index][0]) and inventory_manager.has_quest_flag(repeat_flags[index][1])
	return inventory_manager.new_game_plus_cycle() >= 2 or inventory_manager.has_quest_flag("museum_repeat_" + _bestiary_gallery_ids()[index])

func _on_museum_diorama_input(event: InputEvent) -> void:
	var activate := false
	if event is InputEventMouseButton:
		var mouse_event := event as InputEventMouseButton
		activate = mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
	elif event is InputEventScreenTouch:
		var touch_event := event as InputEventScreenTouch
		activate = touch_event.pressed
	if activate:
		_museum_inspect_diorama()

func _museum_inspect_diorama() -> void:
	museum_diorama_zoomed = not museum_diorama_zoomed
	var target_scale := Vector2.ONE * (1.18 if museum_diorama_zoomed else 1.0)
	var inspection := create_tween()
	inspection.tween_property(museum_diorama, "scale", target_scale, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	museum_hall_status.text = "CLOSE INSPECTION · TAP THE DIORAMA AGAIN" if museum_diorama_zoomed else "DIORAMA VIEW · TAP TO INSPECT"
	ambience_audio.call("play_sfx", "bestiary_gallery_open")

func _museum_select_hall(hall_index: int) -> void:
	museum_hall_index = clampi(hall_index, 0, 3)
	var ranges := [[0, 1, 2], [3, 4, 5, 9], [6, 7, 8], [9]]
	if museum_hall_index == 3 and not inventory_manager.has_quest_flag("bestiary_complete_reward_unlocked"):
		museum_hall_status.text = "THE CROWN ROOM IS SEALED · COMPLETE ALL TEN RECORDS."
		ambience_audio.call("play_sfx", "bestiary_gallery_secret")
		return
	if not ranges[museum_hall_index].is_empty():
		bestiary_gallery_index = int(ranges[museum_hall_index][0])
	bestiary_gallery_frame = 0
	_update_bestiary_gallery(true)
	_update_museum_exhibition()
	var hall_cues := ["bestiary_museum_common", "bestiary_museum_boss", "bestiary_museum_secret", "bestiary_museum_crown"]
	ambience_audio.call("play_sfx", hall_cues[museum_hall_index])

func _update_museum_exhibition() -> void:
	if not is_instance_valid(museum_diorama):
		return
	var scenes := ["res://assets/bestiary/museum_common_hall.svg", "res://assets/bestiary/museum_boss_wing.svg", "res://assets/bestiary/museum_secret_wing.svg", "res://assets/bestiary/museum_crown_room.svg"]
	var unlocked := museum_hall_index != 3 or inventory_manager.has_quest_flag("bestiary_complete_reward_unlocked")
	museum_diorama.texture = load(scenes[museum_hall_index]) as Texture2D
	museum_diorama.scale = Vector2.ONE
	museum_diorama_zoomed = false
	museum_diorama.pivot_offset = museum_diorama.size * 0.5
	museum_diorama.modulate = Color(0.5, 0.5, 0.5, 0.35)
	var exhibit_fade := create_tween()
	exhibit_fade.tween_property(museum_diorama, "modulate", Color.WHITE if unlocked else Color(0.22, 0.18, 0.27, 1.0), 0.22)
	for i in range(museum_hall_buttons.size()):
		museum_hall_buttons[i].disabled = i == 3 and not inventory_manager.has_quest_flag("bestiary_complete_reward_unlocked")
		museum_hall_buttons[i].add_theme_stylebox_override("normal", _button_style(Color("#66503b") if i == museum_hall_index else Color("#30263d")))
	var names := ["COMMON HALL · THE FIRST SHAPES", "BOSS WING · THREE SEALED ARENAS", "SECRET WING · THE UNWRITTEN KEEPERS", "CROWN ROOM · TEN NAMES REMEMBERED"]
	museum_hall_status.text = names[museum_hall_index] if unlocked else "SEALED EXHIBITION · DISCOVER ALL TEN CREATURES."
	if museum_hall_index == 3 and unlocked:
		bestiary_gallery_title.text = "CROWN OF TEN NAMES · THE FINAL EXHIBIT"
		bestiary_gallery_details.text = "THE TEN REMEMBERED. The crown room records full discovery in this save slot."
	if is_instance_valid(museum_scene_tween) and museum_scene_tween.is_running():
		museum_scene_tween.kill()
	if is_instance_valid(museum_trophy_icon):
		museum_trophy_icon.rotation = 0.0
		var trophy_ids := ["root", "mirror", "seraph", "warden", "matron", "archon", "guardian"]
		var trophy_index := bestiary_gallery_index - 3
		if trophy_index >= 0 and trophy_index < trophy_ids.size() and _bestiary_gallery_defeated(bestiary_gallery_index):
			museum_trophy_icon.texture = load("res://assets/bestiary/trophy_" + trophy_ids[trophy_index] + ".svg") as Texture2D
			museum_trophy_icon.modulate = Color.WHITE
		else:
			museum_trophy_icon.texture = load("res://assets/bestiary/museum_trophy.svg") as Texture2D
			museum_trophy_icon.modulate = Color("#554b5d")
		museum_scene_tween = create_tween().set_loops()
		museum_scene_tween.tween_property(museum_trophy_icon, "rotation", 0.12, 0.5)
		museum_scene_tween.tween_property(museum_trophy_icon, "rotation", -0.12, 1.0)
		museum_scene_tween.tween_property(museum_trophy_icon, "rotation", 0.0, 0.5)

func _museum_select_history_slot(slot_number: int) -> void:
	museum_history_slot = clampi(slot_number, 1, InventoryScript.SAVE_SLOT_COUNT)
	museum_history_status.text = _museum_slot_summary(museum_history_slot)
	for i in range(museum_history_buttons.size()):
		museum_history_buttons[i].add_theme_stylebox_override("normal", _button_style(Color("#66503b") if i + 1 == museum_history_slot else Color("#30263d")))
	ambience_audio.call("play_sfx", "bestiary_gallery_open")

func _museum_slot_summary(slot_number: int) -> String:
	var config := ConfigFile.new()
	var error := config.load(inventory_manager.save_path(slot_number))
	if error != OK:
		return "SLOT %d · EMPTY / NO ARCHIVE" % slot_number
	var flags: PackedStringArray = config.get_value("journal", "flags", PackedStringArray())
	var discovered := 0
	for flag in ["bestiary_seen_hollowling", "bestiary_seen_thorn", "bestiary_seen_wraith", "bestiary_seen_arena_15", "bestiary_seen_arena_16", "bestiary_seen_arena_17", "bestiary_seen_secret_18", "bestiary_seen_secret_19", "bestiary_seen_secret_20", "bestiary_seen_afterglow_guardian"]:
		if flags.has(flag):
			discovered += 1
	var trophies := 0
	for flag in ["bestiary_trophy_root", "bestiary_trophy_mirror", "bestiary_trophy_seraph", "bestiary_trophy_warden", "bestiary_trophy_matron", "bestiary_trophy_archon", "bestiary_trophy_guardian"]:
		if flags.has(flag):
			trophies += 1
	var puzzle_states: Dictionary = config.get_value("world", "puzzle_states", {})
	var cycle := int(puzzle_states.get("ngplus_cycle", 0))
	return "SLOT %d HISTORY · BESTIARY %d%% · TROPHIES %d/7 · CYCLE %d%s" % [slot_number, discovered * 10, trophies, cycle, " · CROWN" if flags.has("bestiary_crown_claimed") else ""]

func _museum_hall_entries() -> Array[int]:
	match museum_hall_index:
		0:
			return [0, 1, 2]
		1:
			return [3, 4, 5, 9]
		2:
			return [6, 7, 8]
		3:
			return [9]
	return [0, 1, 2]

func _gallery_previous_creature() -> void:
	var entries := _museum_hall_entries()
	var position := entries.find(bestiary_gallery_index)
	bestiary_gallery_index = entries[posmod(position - 1, entries.size())]
	bestiary_gallery_frame = 0
	_update_bestiary_gallery(true)
	_update_museum_exhibition()
	ambience_audio.call("play_sfx", "bestiary_gallery_open")

func _gallery_next_creature() -> void:
	var entries := _museum_hall_entries()
	var position := entries.find(bestiary_gallery_index)
	bestiary_gallery_index = entries[posmod(position + 1, entries.size())]
	bestiary_gallery_frame = 0
	_update_bestiary_gallery(true)
	_update_museum_exhibition()
	ambience_audio.call("play_sfx", "bestiary_gallery_open")

func _gallery_previous_frame() -> void:
	bestiary_gallery_frame = posmod(bestiary_gallery_frame - 1, 6)
	_update_bestiary_gallery()

func _gallery_next_frame() -> void:
	bestiary_gallery_frame = posmod(bestiary_gallery_frame + 1, 6)
	_update_bestiary_gallery()

func _set_bestiary_gallery_zoom(value: float) -> void:
	bestiary_gallery_zoom_value = clampf(value, 0.75, 2.4)
	if is_instance_valid(bestiary_gallery_portrait):
		bestiary_gallery_portrait.scale = Vector2.ONE * bestiary_gallery_zoom_value

func _bestiary_trophy_count() -> int:
	var trophies := ["bestiary_trophy_root", "bestiary_trophy_mirror", "bestiary_trophy_seraph", "bestiary_trophy_warden", "bestiary_trophy_matron", "bestiary_trophy_archon", "bestiary_trophy_guardian"]
	var total := 0
	for flag in trophies:
		if inventory_manager.has_quest_flag(flag):
			total += 1
	return total

func _bestiary_milestone_count() -> int:
	var total := 0
	for threshold in [25, 50, 75, 100]:
		if inventory_manager.has_quest_flag("bestiary_achievement_%d" % threshold):
			total += 1
	return total

func _bestiary_discovery_count() -> int:
	var flags := ["bestiary_seen_hollowling", "bestiary_seen_thorn", "bestiary_seen_wraith", "bestiary_seen_arena_15", "bestiary_seen_arena_16", "bestiary_seen_arena_17", "bestiary_seen_secret_18", "bestiary_seen_secret_19", "bestiary_seen_secret_20", "bestiary_seen_afterglow_guardian"]
	var total := 0
	for flag in flags:
		if inventory_manager.has_quest_flag(flag):
			total += 1
	return total

func _sync_bestiary_trophies() -> void:
	var defeated_flags := ["arena_boss_15_complete", "arena_boss_16_complete", "arena_boss_17_complete", "secret_boss_18_complete", "secret_boss_19_complete", "secret_boss_20_complete", "ngplus_boss_complete"]
	var trophy_flags := ["bestiary_trophy_root", "bestiary_trophy_mirror", "bestiary_trophy_seraph", "bestiary_trophy_warden", "bestiary_trophy_matron", "bestiary_trophy_archon", "bestiary_trophy_guardian"]
	var trophy_names := ["Crownroot Sigil", "Abbess Shard", "Seraph Star", "Warden Thorn", "Choir Prism", "Nullstar Seal", "Afterglow Crest"]
	for index in range(defeated_flags.size()):
		if inventory_manager.has_quest_flag(defeated_flags[index]) and not inventory_manager.has_quest_flag(trophy_flags[index]):
			inventory_manager.record_event(trophy_flags[index], "Bestiary trophy collected: " + trophy_names[index] + ".")
			ambience_audio.call("play_sfx", "bestiary_trophy")

func _claim_bestiary_completion_reward() -> void:
	if _bestiary_discovery_count() < 10:
		return
	if not inventory_manager.has_quest_flag("bestiary_complete_reward_unlocked"):
		inventory_manager.record_event("bestiary_complete_reward_unlocked", "The complete bestiary has been discovered. The Crown of Ten Names is yours.")
		inventory_manager.puzzle_states["bestiary_crown_pending"] = true
		inventory_manager.save_game()
	if bool(inventory_manager.puzzle_states.get("bestiary_crown_pending", false)) and not inventory_manager.has_item("bestiary_crown"):
		if inventory_manager.add_item("bestiary_crown"):
			inventory_manager.puzzle_states["bestiary_crown_pending"] = false
			inventory_manager.record_event("bestiary_crown_claimed", "Claimed the Crown of Ten Names, the 100% bestiary completion keepsake.")
			ambience_audio.call("play_sfx", "bestiary_trophy")
			inventory_manager.save_game()

func _refresh_start_menu() -> void:
	_sync_bestiary_trophies()
	_claim_bestiary_completion_reward()
	if not is_instance_valid(startup_status_label):
		return
	for index in range(startup_slot_buttons.size()):
		startup_slot_buttons[index].text = ("▶ " if startup_selected_slot == index + 1 else "") + "SLOT %d" % (index + 1)
	var endings := int(inventory_manager.has_quest_flag("ending_memory")) + int(inventory_manager.has_quest_flag("ending_release")) + int(inventory_manager.has_quest_flag("ending_secret"))
	var can_ngplus := inventory_manager.can_begin_new_game_plus()
	var trophy_count := _bestiary_trophy_count()
	var discovered_count := _bestiary_discovery_count()
	var milestone_count := _bestiary_milestone_count()
	var reward_state := "CROWN CLAIMED" if inventory_manager.has_item("bestiary_crown") else ("CROWN WAITING · FREE A SLOT" if bool(inventory_manager.puzzle_states.get("bestiary_crown_pending", false)) else "CROWN SEALED")
	startup_status_label.text = "SLOT %d  ·  %d / 6 KEEPSAKES  ·  CYCLE %d  ·  %d / 3 ENDINGS\nBESTIARY %d%%  ·  TROPHIES %d / 7  ·  MILESTONES %d / 4\n%s  ·  %s" % [inventory_manager.save_slot, inventory_manager.items.size(), inventory_manager.new_game_plus_cycle(), endings, discovered_count * 10, trophy_count, milestone_count, reward_state, "NG+ READY" if can_ngplus else "NG+ SEALED"]
	startup_ngplus_button.disabled = not can_ngplus
	startup_new_game_button.text = "CONFIRM NEW GAME — RESET SLOT %d" % startup_selected_slot if startup_confirm_new_game else "NEW GAME"
	startup_new_game_button.add_theme_stylebox_override("normal", _button_style(Color("#70434a") if startup_confirm_new_game else Color("#49334f")))

func _select_startup_slot(slot_number: int) -> void:
	if slot_number < 1 or slot_number > InventoryScript.SAVE_SLOT_COUNT:
		return
	_switch_save_slot(slot_number)
	startup_selected_slot = slot_number
	startup_confirm_new_game = false
	player.set_physics_process(false)
	_refresh_start_menu()

func _startup_continue() -> void:
	startup_confirm_new_game = false
	inventory_manager.record_event("room_seen_" + str(room_index), "Entered " + ROOM_NAMES[room_index] + ".")
	startup_layer.visible = false
	player.set_physics_process(true)
	message_label.text = "THE ROOTS REMEMBER."
	_update_inventory_ui()
	_update_journal_ui()

func _startup_new_game() -> void:
	if not startup_confirm_new_game:
		startup_confirm_new_game = true
		_refresh_start_menu()
		startup_status_label.text = "This replaces SLOT %d only. The other two slots remain untouched. Press CONFIRM NEW GAME to continue." % startup_selected_slot
		return
	inventory_manager.start_new_game(startup_selected_slot)
	room_index = 0
	altar_used = false
	gallery_progress = 0
	archive_progress = 0
	player.global_position = Vector2(320, 82)
	player.velocity = Vector2.ZERO
	player.equipment_speed_bonus = 0.0
	_init_creatures()
	ambience_audio.call("set_room_theme", 0)
	ambience_audio.call("set_secret_harmony", false)
	ambience_audio.call("set_final_harmony", false)
	ambience_audio.call("set_ending_harmony", false)
	ambience_audio.call("set_ending_variant", "dawn")
	ambience_audio.call("set_ending_scene_phase", 0)
	journal_mode = "field"
	inventory_manager.record_event("room_seen_0", "Entered " + ROOM_NAMES[0] + ".")
	startup_confirm_new_game = false
	startup_layer.visible = false
	player.set_physics_process(true)
	message_label.text = "A NEW JOURNEY BEGINS."
	_update_inventory_ui()
	_update_journal_ui()
	queue_redraw()

func _startup_new_game_plus() -> void:
	if not inventory_manager.can_begin_new_game_plus():
		return
	var cycle := inventory_manager.begin_new_game_plus()
	if cycle <= 0:
		return
	room_index = 0
	_change_room(0)
	startup_layer.visible = false
	player.set_physics_process(true)
	ambience_audio.call("set_ending_harmony", true)
	message_label.text = "NEW GAME+ · CYCLE %d — THE MEMORIES REMAIN." % cycle
	_update_inventory_ui()
	_update_journal_ui()

func _open_postgame_menu() -> void:
	if not _has_named_ending() or not is_instance_valid(postgame_panel):
		return
	postgame_panel.visible = true
	postgame_section = "main"
	if is_instance_valid(inventory_panel):
		inventory_panel.visible = false
	if is_instance_valid(journal_panel):
		journal_panel.visible = false
	if is_instance_valid(player):
		player.velocity = Vector2.ZERO
		player.set_physics_process(false)
	_show_postgame_section("main")

func _close_postgame_menu() -> void:
	if is_instance_valid(postgame_panel):
		postgame_panel.visible = false
	if is_instance_valid(player):
		player.set_physics_process(true)

func _show_postgame_section(section: String) -> void:
	postgame_section = section
	var labels: Array[String] = []
	var body := ""
	match section:
		"main":
			body = "The first journey is complete. Revisit every ending, recover the memories, test the Afterglow lights, and see what the five companions remember."
			labels = ["CONTINUE JOURNEY", "ENDING GALLERY", "MEMORY ARCHIVE", "AFTERGLOW TRIALS", "STATISTICS", "ACHIEVEMENTS", "NEW GAME+", "DIFFICULTY"]
			body += "\n\nCYCLE %d · %s" % [inventory_manager.new_game_plus_cycle(), ["STORY", "STANDARD", "ECLIPSE"][inventory_manager.difficulty_level()]]

		"gallery":
			body = "ENDING GALLERY\nReplay only endings recorded in this save slot. The sixth light appears after the third New Game+ cycle and its secret requirements."
			labels = ["FIRST DAWN", "RETURNING VOICES", "UNWRITTEN KEEPER", "SIXTH LIGHT", "BACK", "", "", ""]

		"memories":
			body = "MEMORY ARCHIVE\nThree hidden recollections can be replayed here. The archive never reveals a memory that has not been found."
			labels = ["CANDLE WISP", "HUSH MOTH", "ROOTKEEPER", "BACK", "", ""]

		"trials":
			var trial_one := inventory_manager.has_quest_flag("afterglow_trial_echo")
			var trial_two := inventory_manager.has_quest_flag("afterglow_trial_bonds")
			var trial_three := inventory_manager.has_quest_flag("afterglow_trial_final")
			body = "AFTERGLOW CHALLENGES\nI · Three lights: right, left, centre.\nII · Bring three Devoted companions to the lower dais.\nIII · Record all endings and hidden memories, then read the final page.\n\nPROGRESS: %s / %s / %s" % ["DONE" if trial_one else "WAITING", "DONE" if trial_two else "WAITING", "DONE" if trial_three else "WAITING"]
			labels = ["RETURN TO AFTERGLOW", "BACK", "", "", "", ""]

		"difficulty":
			body = "WORLD DIFFICULTY\nChoose the challenge for the Afterglow guardian. Your choice is saved in this slot.\n\nSTORY · A gentler sequence.\nSTANDARD · The intended pattern.\nECLIPSE · A longer, less forgiving pattern."
			labels = ["STORY", "STANDARD", "ECLIPSE", "BACK", "", "", "", ""]
		"newgameplus":
			body = "NEW GAME+ · CYCLE %d\nThe old world remains remembered. Your keepsakes, bonds, endings, archive and achievements are preserved. Three new chambers, five companion trials and the Afterglow guardian await.\n\nBegin the next cycle?" % (inventory_manager.new_game_plus_cycle() + 1)
			labels = ["BEGIN NEW CYCLE", "BACK", "", "", "", "", "", ""]
		"stats":
			var seconds := inventory_manager.stat_value("playtime_seconds")
			body = "JOURNEY STATISTICS\nRooms discovered: %d / 14\nKeepsakes recorded: %d\nHidden memories: %d / 3\nEndings unlocked: %d / 3\nAfterglow trials: %d / 3\nPost-finale companion moments: %d / 5\nNew Game+ chamber discoveries: %d\nCompanion trials completed: %d\nAfterglow guardians resolved: %d\nNew Game+ cycles: %d\nCycle rewards: %d\nCompanion blessings: %d\nDifficulty: %s\nPlay time: %02d:%02d:%02d" % [inventory_manager.stat_value("rooms_discovered"), inventory_manager.stat_value("relics_found"), inventory_manager.stat_value("memories_found"), inventory_manager.stat_value("endings_unlocked"), inventory_manager.stat_value("afterglow_trials"), inventory_manager.stat_value("epilogue_interactions"), inventory_manager.stat_value("ngplus_secret_rooms"), inventory_manager.stat_value("ngplus_companion_quests"), inventory_manager.stat_value("ngplus_bosses"), inventory_manager.new_game_plus_cycle(), int(inventory_manager.puzzle_states.get("ngplus_reward_shards", 0)), int(inventory_manager.puzzle_states.get("stat_companion_blessings", 0)), ["STORY", "STANDARD", "ECLIPSE"][inventory_manager.difficulty_level()], int(seconds / 3600), int(seconds / 60) % 60, seconds % 60]
			labels = ["BACK", "", "", "", "", ""]

		"achievements":
			var achievement_rows := [
				["first_steps", "FIRST STEPS"], ["five_rooms", "ROOMKEEPER"], ["all_rooms", "NO ROOM LEFT"],
				["first_keepsake", "A SMALL LIGHT"], ["relic_archivist", "RELIC ARCHIVIST"], ["first_memory", "REMEMBERED"],
				["all_memories", "THREE PROMISES"], ["first_ending", "THE PAGE TURNS"], ["all_endings", "THREE WAYS HOME"],
				["afterglow_found", "BEYOND THE PAGE"], ["afterglow_trials", "AFTERGLOW TESTED"], ["five_devoted", "FIVE DEVOTED"],
				["epilogue_circle", "STILL TOGETHER"], ["first_cycle", "SECOND STORY"], ["five_companion_trials", "FIVE PROMISES"],
				["afterglow_boss", "THE LAST ECHO"], ["two_cycles", "WORLDS WITHIN WORLDS"], ["three_secrets", "HIDDEN HORIZONS"],
				["cycle_secret", "THE SIXTH LIGHT"]
			]
			var unlocked := 0
			for achievement in achievement_rows:
				if inventory_manager.has_quest_flag("achievement_" + str(achievement[0])):
					unlocked += 1
				body += ("\n[x] " if inventory_manager.has_quest_flag("achievement_" + str(achievement[0])) else "\n[ ] ") + str(achievement[1])
			body = "ACHIEVEMENTS · %d / %d%s" % [unlocked, achievement_rows.size(), body]
			labels = ["BACK", "", "", "", "", ""]

	postgame_text.text = body
	for index in range(postgame_action_buttons.size()):
		var button := postgame_action_buttons[index]
		button.text = str(labels[index]) if index < labels.size() else ""
		button.visible = not button.text.is_empty()
		button.disabled = not button.visible
		if section == "gallery" and index < 4:
			var ending_flags := ["ending_memory", "ending_release", "ending_secret", "ending_cycle_secret"]
			button.disabled = not inventory_manager.has_quest_flag(ending_flags[index])
		elif section == "memories" and index < 3:
			var memory_flags := ["hidden_memory_wisp", "hidden_memory_moth", "hidden_memory_rootkeeper"]
			button.disabled = not inventory_manager.has_quest_flag(memory_flags[index])
		elif section == "main" and index == 6:
			button.disabled = not (inventory_manager.has_quest_flag("ending_memory") and inventory_manager.has_quest_flag("ending_release") and inventory_manager.has_quest_flag("ending_secret"))
		elif section == "difficulty" and index < 3:
			button.disabled = index == inventory_manager.difficulty_level()

func _postgame_action(action_index: int) -> void:
	if action_index < 0 or action_index >= postgame_action_buttons.size():
		return
	var action_id := ""
	match postgame_section:
		"main":
			action_id = ["continue", "gallery", "memories", "trials", "stats", "achievements", "newgameplus", "difficulty"][action_index]
		"gallery":
			action_id = ["replay_dawn", "replay_release", "replay_secret", "replay_cycle_secret", "back", "", "", ""][action_index]
		"memories":
			action_id = ["memory_wisp", "memory_moth", "memory_rootkeeper", "back", "", ""][action_index]
		"trials", "stats", "achievements", "newgameplus":
			action_id = "go_afterglow" if postgame_section == "trials" and action_index == 0 else ("start_ngplus" if postgame_section == "newgameplus" and action_index == 0 else ("back" if action_index == 0 or (postgame_section in ["trials", "newgameplus"] and action_index == 1) else ""))
		"difficulty":
			action_id = ["difficulty_story", "difficulty_standard", "difficulty_eclipse", "back", "", "", "", ""][action_index]
	match action_id:
		"continue":
			_close_postgame_menu()
		"gallery", "memories", "trials", "stats", "achievements", "newgameplus", "difficulty":
			_show_postgame_section(action_id)
		"difficulty_story", "difficulty_standard", "difficulty_eclipse":
			var selected_difficulty := 0 if action_id == "difficulty_story" else (1 if action_id == "difficulty_standard" else 2)
			inventory_manager.set_difficulty(selected_difficulty)
			_show_postgame_section("difficulty")
		"start_ngplus":
			if inventory_manager.has_quest_flag("ending_memory") and inventory_manager.has_quest_flag("ending_release") and inventory_manager.has_quest_flag("ending_secret"):
				var cycle := inventory_manager.begin_new_game_plus()
				room_index = 0
				_change_room(0)
				_close_postgame_menu()
				message_label.text = "NEW GAME+ · CYCLE %d — the old memories travel with you." % cycle
				ambience_audio.call("set_ending_harmony", true)
		"back":
			_show_postgame_section("main")
		"replay_dawn", "replay_release", "replay_secret", "replay_cycle_secret":
			var variant := "dawn" if action_id == "replay_dawn" else ("release" if action_id == "replay_release" else ("secret" if action_id == "replay_secret" else "cycle_secret"))
			var flag := "ending_memory" if variant == "dawn" else ("ending_release" if variant == "release" else ("ending_secret" if variant == "secret" else "ending_cycle_secret"))
			if inventory_manager.has_quest_flag(flag):
				postgame_panel.visible = false
				finale_emote_kind = variant
				_start_ending_cinematic(variant)
		"memory_wisp", "memory_moth", "memory_rootkeeper":
			var memory_id := "hidden_memory_wisp" if action_id == "memory_wisp" else ("hidden_memory_moth" if action_id == "memory_moth" else "hidden_memory_rootkeeper")
			if inventory_manager.has_quest_flag(memory_id):
				postgame_panel.visible = false
				postgame_return_after_dialogue = true
				_replay_memory(memory_id)
		"go_afterglow":
			if room_index != 10:
				_change_room(10)
			_close_postgame_menu()

func _button_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#a47aa7")
	style.set_border_width_all(2)
	style.set_corner_radius_all(4)
	return style

func _desktop_panel_style(fill: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = Color("#80658f")
	style.set_border_width_all(3)
	style.set_corner_radius_all(0)
	style.shadow_color = Color(0.02, 0.01, 0.04, 0.82)
	style.shadow_size = 8
	style.content_margin_left = 10.0
	style.content_margin_top = 9.0
	style.content_margin_right = 10.0
	style.content_margin_bottom = 9.0
	style.anti_aliasing = false
	return style

func _apply_desktop_button_skin(button: Button) -> void:
	if button == null:
		return
	var accent := Color("#9274a5")
	var button_text := button.text.to_upper()
	if button_text.contains("DROP"):
		accent = Color("#a85f69")
	elif button_text.contains("RELIC") or button_text.contains("EQUIP"):
		accent = Color("#a78ac5")
	elif button_text.contains("JOURNAL") or button_text.contains("FIELD") or button_text.contains("RECORD"):
		accent = Color("#7895ad")
	elif button_text.contains("SAVE"):
		accent = Color("#9b895d")
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color("#211a2b")
	normal.border_color = Color("#51405e")
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(0)
	normal.content_margin_left = 5.0
	normal.content_margin_right = 5.0
	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color("#33253f")
	hover.border_color = accent
	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color("#493650")
	pressed.border_color = Color("#e0c49a")
	var disabled := normal.duplicate() as StyleBoxFlat
	disabled.bg_color = Color("#17131d")
	disabled.border_color = Color("#39313f")
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", hover)
	button.add_theme_stylebox_override("disabled", disabled)
	button.add_theme_color_override("font_color", Color("#e4d7e9"))
	button.add_theme_color_override("font_hover_color", Color("#fff0cf"))
	button.add_theme_color_override("font_pressed_color", Color("#fff0cf"))
	button.add_theme_color_override("font_disabled_color", Color("#827888"))
	button.add_theme_color_override("font_outline_color", Color("#0b0810"))
	button.add_theme_constant_override("outline_size", 1)
	button.add_theme_font_size_override("font_size", 10)

func _process(delta: float) -> void:
	if key_rebind_event_consumed:
		key_rebind_event_consumed = false
	elif Input.is_action_just_pressed("pause"):
		if is_instance_valid(settings_root) and settings_root.visible:
			_close_settings()
		else:
			_open_settings()
	if is_instance_valid(settings_root) and settings_root.visible:
		return
	if is_instance_valid(startup_layer) and startup_layer.visible:
		return
	ambient_clock += delta
	ambient_redraw_accumulator += delta
	var quality_profile: Dictionary = settings_manager.call("get_quality_profile")
	var redraw_interval := float(quality_profile.get("redraw_interval", 0.08))
	if ambient_redraw_accumulator >= redraw_interval:
		ambient_redraw_accumulator = fposmod(ambient_redraw_accumulator, redraw_interval)
		queue_redraw()
	if _is_desktop_build() and is_instance_valid(journal_panel):
		var journal_style := _desktop_panel_style(Color("#100d18"))
		var journal_pulse := 0.5 + 0.5 * sin(ambient_clock * 1.65)
		journal_style.border_color = Color("#80658f").lerp(Color("#d4b77c"), journal_pulse * 0.42)
		journal_style.shadow_color = Color(0.18, 0.10, 0.24, 0.62 + journal_pulse * 0.20)
		journal_style.shadow_size = 7 + int(round(journal_pulse * 3.0))
		journal_panel.add_theme_stylebox_override("panel", journal_style)
	if bestiary_notification_time > 0.0:
		bestiary_notification_time = maxf(0.0, bestiary_notification_time - delta)
		if bestiary_notification_time <= 0.0 and is_instance_valid(message_label) and message_label.text.begins_with("NEW BESTIARY"):
			message_label.text = ""
	if journal_panel.visible and journal_page == "bestiary":
		_update_bestiary_portrait_animation()
	if ending_gallery_replay_time > 0.0:
		ending_gallery_replay_time = maxf(0.0, ending_gallery_replay_time - delta)
		ending_gallery_replay_elapsed += delta
		queue_redraw()
		if ending_gallery_replay_time <= 0.0:
			_finish_secret_ending_replay()
		return
	if is_instance_valid(ending_gallery_panel) and ending_gallery_panel.visible:
		return
	secret_boss_hit_time = maxf(0.0, secret_boss_hit_time - delta)
	if secret_boss_intro_time > 0.0:
		secret_boss_intro_time = maxf(0.0, secret_boss_intro_time - delta)
		secret_boss_intro_elapsed += delta
		queue_redraw()
		if secret_boss_intro_time <= 0.0 and secret_boss_player_frozen and is_instance_valid(player):
			secret_boss_player_frozen = false
			player.set_physics_process(true)
	if secret_boss_death_time > 0.0:
		secret_boss_death_time = maxf(0.0, secret_boss_death_time - delta)
		secret_boss_death_elapsed += delta
		queue_redraw()
		if secret_boss_death_time <= 0.0 and secret_boss_player_frozen and is_instance_valid(player):
			secret_boss_player_frozen = false
			player.set_physics_process(true)
	_update_hostile_death_effects(delta)
	_process_pending_rare_rewards()
	rare_reward_cinematic_time = maxf(0.0, rare_reward_cinematic_time - delta)
	guardian_intro_time = maxf(0.0, guardian_intro_time - delta)
	if arena_boss_cinematic_time > 0.0:
		arena_boss_cinematic_elapsed += delta
		arena_boss_cinematic_time = maxf(0.0, arena_boss_cinematic_time - delta)
		if arena_boss_cinematic_kind == "finisher":
			_update_boss_finisher_camera(delta)
			_update_boss_finisher_cues()
		if arena_boss_cinematic_time <= 0.0:
			arena_boss_cinematic_kind = ""
			arena_boss_finisher_cue_mask = 0
			arena_boss_camera_shake = 0.0
			if is_instance_valid(arena_boss_camera):
				arena_boss_camera.zoom = arena_boss_camera_zoom_base
				arena_boss_camera.offset = Vector2.ZERO
	if guardian_ascension_cinematic_time > 0.0:
		guardian_ascension_cinematic_time = maxf(0.0, guardian_ascension_cinematic_time - delta)
		queue_redraw()
		if guardian_ascension_cinematic_time <= 0.0 and guardian_ascension_started:
			guardian_ascension_started = false
			if is_instance_valid(ambience_audio):
				ambience_audio.call("set_guardian_ascension", false)
	playtime_tick += delta
	if playtime_tick >= 1.0:
		var elapsed_seconds := int(playtime_tick)
		playtime_tick -= float(elapsed_seconds)
		inventory_manager.puzzle_states["stat_playtime_seconds"] = int(inventory_manager.puzzle_states.get("stat_playtime_seconds", 0)) + elapsed_seconds
		if int(inventory_manager.puzzle_states["stat_playtime_seconds"]) % 15 < elapsed_seconds:
			inventory_manager.save_game()
	if is_instance_valid(postgame_button):
		postgame_button.visible = _has_named_ending()
	if is_instance_valid(ngplus_journal_button):
		ngplus_journal_button.visible = inventory_manager.new_game_plus_cycle() > 0
	ngplus_boss_animation += delta
	guardian_transformation_time = minf(1.0, guardian_transformation_time + delta * 0.42)
	ability_cooldown = maxf(0.0, ability_cooldown - delta)
	ability_effect_time = maxf(0.0, ability_effect_time - delta)
	if companion_combo_time > 0.0:
		companion_combo_time = maxf(0.0, companion_combo_time - delta)
		companion_combo_elapsed += delta
		var chain_duration := float(maxi(0, companion_combo_participants.size() - 1)) * 0.42
		if companion_combo_elapsed < chain_duration:
			companion_combo_stage = "chain"
			companion_combo_stage_index = mini(int(floor(companion_combo_elapsed / 0.42)), companion_combo_participants.size() - 2)
		elif companion_combo_elapsed < chain_duration + 1.15:
			companion_combo_stage = "finisher"
			companion_combo_stage_index = maxi(0, companion_combo_participants.size() - 1)
		else:
			companion_combo_stage = "resolve"
			companion_combo_stage_index = -1
		if companion_combo_time <= 0.0:
			companion_combo_kind = ""
			companion_combo_count = 0
			companion_combo_stage = "idle"
			companion_combo_stage_index = -1
			companion_combo_participants.clear()
			companion_combo_relic = ""
	companion_combat_effect_time = maxf(0.0, companion_combat_effect_time - delta)
	companion_attack_anim = maxf(0.0, companion_attack_anim - delta)
	basic_attack_cooldown = maxf(0.0, basic_attack_cooldown - delta)
	basic_attack_flash = maxf(0.0, basic_attack_flash - delta)
	heavy_attack_cooldown = maxf(0.0, heavy_attack_cooldown - delta)
	heavy_attack_flash = maxf(0.0, heavy_attack_flash - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	dodge_time = maxf(0.0, dodge_time - delta)
	melee_combo_timer = maxf(0.0, melee_combo_timer - delta)
	if melee_combo_timer <= 0.0:
		melee_combo_count = 0
	for enemy_state in hostile_creatures:
		enemy_state.hit_flash = maxf(0.0, float(enemy_state.get("hit_flash", 0.0)) - delta)
	if companion_combat_effect_time <= 0.0:
		companion_combat_effect_kind = ""
		companion_combat_target_type = ""
	treasure_reveal_time = maxf(0.0, treasure_reveal_time - delta)
	rune_reveal_time = maxf(0.0, rune_reveal_time - delta)
	creature_reveal_time = maxf(0.0, creature_reveal_time - delta)
	concordance_pulse_time = maxf(0.0, concordance_pulse_time - delta)
	finale_emote_time = maxf(0.0, finale_emote_time - delta)
	if concordance_pulse_time > 0.0:
		concordance_animation_time += delta
	if finale_emote_time > 0.0 or finale_cinematic_active or room_index >= 8:
		queue_redraw()
	if is_instance_valid(player):
		player.ability_speed_bonus = 0.65 if ability_effect_time > 0.0 else (0.25 if concordance_pulse_time > 0.0 else 0.0)
	combat_invulnerability = maxf(0.0, combat_invulnerability - delta)
	boss_attack_timer = maxf(0.0, boss_attack_timer - delta)
	boss_attack_flash = maxf(0.0, boss_attack_flash - delta)
	if boss_attack_windup > 0.0:
		boss_attack_windup = maxf(0.0, boss_attack_windup - delta)
		if boss_attack_windup <= 0.0:
			_resolve_guardian_attack()
	_update_hostile_creatures(delta)
	_update_hostile_projectiles(delta)
	if room_index == 13 and not inventory_manager.has_quest_flag("ngplus_boss_complete"):
		_update_guardian_battle(delta)
	if room_index >= 15 and room_index <= 17:
		_update_arena_boss(delta)
	elif room_index >= 18 and room_index <= 20:
		_update_secret_arena_boss(delta)
	_update_creatures(delta)
	if finale_cinematic_active:
		_update_ending_cinematic(delta)
	if is_instance_valid(postgame_panel) and postgame_panel.visible:
		if Input.is_action_just_pressed("interact"):
			_close_postgame_menu()
		return
	if is_instance_valid(dialogue_panel) and dialogue_panel.visible:
		if Input.is_action_just_pressed("interact"):
			if finale_cinematic_active:
				_skip_ending_cinematic()
			else:
				_close_dialogue()
		return
	if secret_boss_intro_time > 0.0 or secret_boss_death_time > 0.0:
		return
	var aim_input := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if aim_input.length_squared() > 0.01:
		if absf(aim_input.x) > absf(aim_input.y):
			aim_direction = Vector2(signf(aim_input.x), 0.0)
		else:
			aim_direction = Vector2(0.0, signf(aim_input.y))
		if is_instance_valid(player):
			player.facing = aim_direction
	if Input.is_action_just_pressed("ability_cycle"):
		_cycle_equipped_ability()
	if Input.is_action_just_pressed("drop_item") and is_instance_valid(inventory_panel) and inventory_panel.visible:
		_drop_selected()
	if Input.is_action_just_pressed("fullscreen_toggle"):
		_toggle_fullscreen()
	if Input.is_action_just_pressed("ability"):
		_activate_ability()
	if Input.is_action_just_pressed("attack"):
		_perform_basic_attack()
	if Input.is_action_just_pressed("heavy_attack"):
		_perform_heavy_attack()
	if Input.is_action_just_pressed("dodge"):
		_perform_dodge()
	if Input.is_action_just_pressed("journal_toggle"):
		_toggle_journal()
	if Input.is_action_just_pressed("interact"):
		_try_interact()
	if Input.is_action_just_pressed("inventory_toggle"):
		_toggle_inventory()
	inventory_label.text = "SAVE %d  ·  ITEMS %d/%d" % [inventory_manager.save_slot, inventory_manager.items.size(), InventoryScript.MAX_SLOTS]
	if is_instance_valid(combat_health_label):
		combat_health_label.text = "VITALITY  %d / %d" % [combat_health, combat_max_health]
	if is_instance_valid(ability_button):
		ability_button.text = "SPACE · RELIC" if ability_cooldown <= 0.0 else "WAIT %.1f" % ability_cooldown
		ability_button.disabled = ability_cooldown > 0.0 or _equipped_ability_kind().is_empty()
	if is_instance_valid(ability_cycle_button):
		ability_cycle_button.disabled = _equipped_ability_ids().size() < 2
	if is_instance_valid(heavy_attack_button):
		heavy_attack_button.disabled = heavy_attack_cooldown > 0.0
		heavy_attack_button.text = "WAIT" if heavy_attack_cooldown > 0.0 else "HEAVY"
	if is_instance_valid(dodge_button):
		dodge_button.disabled = dodge_cooldown > 0.0
		dodge_button.text = "WAIT" if dodge_cooldown > 0.0 else "DODGE"
	if is_instance_valid(journal_panel) and journal_panel.visible:
		_update_journal_ui()
	var nearby := _get_nearby_pickup()
	var chest := _get_nearby_chest()
	var altar_distance := player.global_position.distance_to(Vector2(320, 220))
	var gate_distance := player.global_position.distance_to(Vector2(320, 65))
	var secret_distance := player.global_position.distance_to(Vector2(580, 300))
	var creature := _get_nearby_creature()
	if not nearby.is_empty():
		message_label.text = "E / TAP — Pick up " + inventory_manager.item_name(str(nearby.id))
		interact_button.visible = true
	elif not chest.is_empty():
		message_label.text = "E / TAP — Open " + str(chest.name)
		interact_button.visible = true
	elif not creature.is_empty():
		message_label.text = "E / TAP — Speak with " + str(creature.name)
		interact_button.visible = true
	elif room_index == 0 and altar_distance < 54.0 and not altar_used:
		message_label.text = "E / TAP — Examine the forgotten altar"
		interact_button.visible = true
	elif room_index == 1 and secret_distance < 48.0:
		message_label.text = "E / TAP — Open the hidden passage" if inventory_manager.secret_unlocked else "A sealed seam. The root key may fit."
		interact_button.visible = inventory_manager.secret_unlocked
	elif room_index == 3 and _near_any_point([Vector2(200, 210), Vector2(320, 210), Vector2(440, 210)], 38.0):
		message_label.text = "E / TAP — Ring the bell"
		interact_button.visible = true
	elif room_index == 4 and _near_any_point([Vector2(200, 190), Vector2(320, 190), Vector2(440, 190)], 38.0):
		message_label.text = "E / TAP — Adjust the mirror"
		interact_button.visible = true
	elif room_index == 1 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Enter the Echo Gallery"
		interact_button.visible = true
	elif room_index == 3 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — " + ("Enter the Rain Archive" if inventory_manager.has_quest_flag("gallery_puzzle_solved") else "Three bells remain silent")
		interact_button.visible = inventory_manager.has_quest_flag("gallery_puzzle_solved")
	elif room_index == 3 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Vestibule"
		interact_button.visible = true
	elif room_index == 4 and player.global_position.distance_to(Vector2(320, 65)) < 58.0:
		message_label.text = "E / TAP — Return to the Echo Gallery"
		interact_button.visible = true
	elif room_index == 4 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Follow the hidden reflection" if inventory_manager.has_quest_flag("archive_puzzle_solved") and inventory_manager.has_quest_flag("secret_path_revealed") else "A seam waits behind the last reflection."
		interact_button.visible = true
	elif room_index == 5 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Rain Archive"
		interact_button.visible = true
	elif room_index == 5 and player.global_position.distance_to(Vector2(320, 180)) < 45.0 and not inventory_manager.has_quest_flag("silent_bloom_found"):
		message_label.text = "E / TAP — Examine the silent bloom"
		interact_button.visible = true
	elif room_index == 5 and player.global_position.distance_to(Vector2(580, 140)) < 36.0:
		message_label.text = "E / TAP — Listen to the living wall"
		interact_button.visible = true
	elif room_index == 5 and inventory_manager.has_quest_flag("conservatory_secret_open") and player.global_position.distance_to(Vector2(485, 260)) < 38.0:
		message_label.text = "E / TAP — Call the Rootling · Root Ward"
		interact_button.visible = true
	elif room_index == 5 and inventory_manager.has_quest_flag("conservatory_secret_open") and player.global_position.distance_to(Vector2(555, 260)) < 38.0:
		message_label.text = "E / TAP — Call the Hush Moth · Echo Chime"
		interact_button.visible = true
	elif room_index == 5 and inventory_manager.has_quest_flag("root_hollow_chorus_solved") and _near_any_point([Vector2(480, 120), Vector2(520, 120), Vector2(560, 120)], 30.0):
		message_label.text = "E / TAP — Play the three glass leaves"
		interact_button.visible = true
	elif room_index == 5 and inventory_manager.has_quest_flag("root_hollow_memory_solved") and _near_any_point([Vector2(480, 175), Vector2(520, 175), Vector2(560, 175)], 30.0):
		message_label.text = "E / TAP — Join the Fivefold Concordance"
		interact_button.visible = true
	elif room_index == 5 and player.global_position.distance_to(Vector2(580, 300)) < 42.0:
		message_label.text = "E / TAP — Enter the Rootbound Observatory" if inventory_manager.has_quest_flag("root_hollow_fivefold_solved") else "A sealed root arch waits for fivefold harmony."
		interact_button.visible = inventory_manager.has_quest_flag("root_hollow_fivefold_solved")
	elif room_index == 6 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Silent Conservatory"
		interact_button.visible = true
	elif room_index == 6 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Enter the First Dawn Vault" if inventory_manager.has_quest_flag("root_observatory_concordance") else "Five companions and the Starroot Lens are needed."
		interact_button.visible = inventory_manager.has_quest_flag("root_observatory_concordance")
	elif room_index == 6 and player.global_position.distance_to(Vector2(320, 280)) < 44.0 and inventory_manager.has_item("starroot_lens"):
		message_label.text = "E / TAP — Call the Fivefold Concordance"
		interact_button.visible = true
	elif room_index == 6 and _near_any_point([Vector2(200, 210), Vector2(320, 210), Vector2(440, 210)], 34.0):
		message_label.text = "E / TAP — Tune the star-root pillars"
		interact_button.visible = not inventory_manager.has_quest_flag("root_observatory_resonance")
	elif room_index == 7 and _near_any_point([Vector2(130, 125), Vector2(510, 125)], 28.0):
		var wisp_memory := player.global_position.distance_to(Vector2(130, 125)) < 28.0
		var memory_flag := "hidden_memory_wisp" if wisp_memory else "hidden_memory_moth"
		message_label.text = "E / TAP — Recover the hidden memory" if inventory_manager.has_quest_flag("rootbound_final_chord") and not inventory_manager.has_quest_flag(memory_flag) else "The memory is already known or still sealed."
		interact_button.visible = inventory_manager.has_quest_flag("rootbound_final_chord") and not inventory_manager.has_quest_flag(memory_flag)
	elif room_index == 7 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Rootbound Observatory"
		interact_button.visible = true
	elif room_index == 7 and _near_any_point([Vector2(200, 175), Vector2(320, 175), Vector2(440, 175)], 34.0):
		message_label.text = "E / TAP — Wake the final memory stone"
		interact_button.visible = not inventory_manager.has_quest_flag("rootbound_final_chord")
	elif room_index == 7 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Follow the Keeper’s call" if inventory_manager.has_quest_flag("rootbound_final_chord") else "A quiet door waits beyond the three memories."
		interact_button.visible = inventory_manager.has_quest_flag("rootbound_final_chord")
	elif room_index == 8 and player.global_position.distance_to(Vector2(320, 285)) < 28.0:
		message_label.text = "E / TAP — Recover the Rootkeeper’s oldest promise" if inventory_manager.has_quest_flag("rootkeeper_trial_solved") and not inventory_manager.has_quest_flag("hidden_memory_rootkeeper") else "The hidden promise is already known or still sealed."
		interact_button.visible = inventory_manager.has_quest_flag("rootkeeper_trial_solved") and not inventory_manager.has_quest_flag("hidden_memory_rootkeeper")
	elif room_index == 8 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the First Dawn Vault"
		interact_button.visible = true
	elif room_index == 8 and player.global_position.distance_to(Vector2(320, 126)) < 42.0:
		message_label.text = "E / TAP — Hear the Rootkeeper" if inventory_manager.has_quest_flag("rootkeeper_trial_solved") else "The Rootkeeper waits for five answers."
		interact_button.visible = inventory_manager.has_quest_flag("rootkeeper_trial_solved")
	elif room_index == 8 and _near_any_point([Vector2(160, 210), Vector2(240, 210), Vector2(320, 210), Vector2(400, 210), Vector2(480, 210)], 30.0):
		message_label.text = "E / TAP — Answer the five companion seals"
		interact_button.visible = not inventory_manager.has_quest_flag("rootkeeper_trial_solved")
	elif room_index == 8 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Enter the Unwritten Room" if inventory_manager.has_quest_flag("rootkeeper_words") else "The far arch remains closed."
		interact_button.visible = inventory_manager.has_quest_flag("rootkeeper_words")
	elif room_index == 9 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Keeper’s Wake"
		interact_button.visible = true
	elif room_index == 9 and player.global_position.distance_to(Vector2(320, 220)) < 48.0:
		message_label.text = "E / TAP — Choose another ending" if _has_named_ending() else "E / TAP — Choose the final remembrance"
		interact_button.visible = true
	elif room_index == 9 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Enter the Afterglow Chamber" if _has_named_ending() else "A final door waits for an ending."
		interact_button.visible = _has_named_ending()
	elif room_index == 10 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Unwritten Room"
		interact_button.visible = true
	elif room_index == 10 and _near_any_point([Vector2(180, 145), Vector2(320, 145), Vector2(460, 145)], 34.0):
		message_label.text = "E / TAP — Answer the three afterglow lights"
		interact_button.visible = not inventory_manager.has_quest_flag("afterglow_trial_echo")
	elif room_index == 10 and player.global_position.distance_to(Vector2(320, 250)) < 42.0:
		message_label.text = "E / TAP — Join the five devoted echoes"
		interact_button.visible = not inventory_manager.has_quest_flag("afterglow_trial_bonds")
	elif room_index == 10 and player.global_position.distance_to(Vector2(320, 190)) < 42.0:
		message_label.text = "E / TAP — Read the final page / secret trial"
		interact_button.visible = true
	elif room_index == 10 and player.global_position.distance_to(Vector2(580, 300)) < 48.0 and bool(inventory_manager.puzzle_states.get("ngplus_active", false)):
		message_label.text = "E / TAP — Enter the Fivefold Crossing · Cycle %d" % inventory_manager.new_game_plus_cycle()
		interact_button.visible = true
	elif room_index == 11 and _near_any_point([Vector2(120, 180), Vector2(190, 180), Vector2(220, 180), Vector2(250, 180), Vector2(320, 180), Vector2(420, 180), Vector2(520, 180)], 32.0):
		message_label.text = "E / TAP — Begin a companion memory trial"
		interact_button.visible = true
	elif room_index == 11 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Afterglow Chamber"
		interact_button.visible = true
	elif room_index == 11 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Enter the Mirror Orchard" if _all_ngplus_companion_quests_complete() else "Five companion memories must be restored."
		interact_button.visible = _all_ngplus_companion_quests_complete()
	elif room_index == 12 and _near_any_point([Vector2(200, 190), Vector2(320, 190), Vector2(440, 190)], 34.0):
		message_label.text = "E / TAP — Align the orchard mirrors"
		interact_button.visible = not inventory_manager.has_quest_flag("ngplus_mirror_gate")
	elif room_index == 12 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Fivefold Crossing"
		interact_button.visible = true
	elif room_index == 12 and player.global_position.distance_to(Vector2(580, 300)) < 48.0:
		message_label.text = "E / TAP — Enter the Heart of Afterglow" if inventory_manager.has_quest_flag("ngplus_mirror_gate") else "The mirror orchard has not opened the final path."
		interact_button.visible = inventory_manager.has_quest_flag("ngplus_mirror_gate")
	elif room_index == 13 and _near_any_point([Vector2(200, 220), Vector2(320, 220), Vector2(440, 220)], 34.0):
		message_label.text = "E / TAP — Answer the Afterglow guardian"
		interact_button.visible = not inventory_manager.has_quest_flag("ngplus_boss_complete")
	elif room_index == 13 and player.global_position.distance_to(Vector2(60, 300)) < 48.0:
		message_label.text = "E / TAP — Return to the Mirror Orchard"
		interact_button.visible = true
	elif room_index >= 15 and room_index <= 17 and player.global_position.distance_to(Vector2(320, 90)) < 42.0:
		message_label.text = "E / TAP — Enter the hidden victory chamber" if inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete") else "A sealed memory waits for the keeper to fall."
		interact_button.visible = inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete")
	elif room_index >= 18 and room_index <= 20:
		message_label.text = "E / TAP — Activate a rune" if not inventory_manager.has_quest_flag("post_arena_trial_" + str(room_index)) else "E / TAP — Claim the chamber relic"
		interact_button.visible = _near_any_point(_post_arena_rune_points(room_index), 30.0) or player.global_position.distance_to(Vector2(320, 245)) < 46.0 or player.global_position.distance_to(Vector2(320, 300)) < 48.0
	elif room_index < 7 and gate_distance < 58.0:
		message_label.text = "E / TAP — " + ("Leave the hidden chamber" if room_index == 2 else "Enter the archway")
		interact_button.visible = true
	else:
		message_label.text = ROOM_NAMES[room_index].to_upper()
		interact_button.visible = false
	if _is_desktop_build():
		message_label.text = message_label.text.replace("E / TAP", "E")
		interact_button.visible = false
	if concordance_pulse_time > 0.0 or room_index == 7 or room_index == 8 or room_index == 9:
		queue_redraw()

func _get_nearby_pickup() -> Dictionary:
	for pickup in PICKUPS:
		if int(pickup.room) != room_index or inventory_manager.has_item(str(pickup.id)):
			continue
		var required_flag := str(pickup.get("requires", ""))
		if not required_flag.is_empty() and not inventory_manager.has_quest_flag(required_flag):
			continue
		if bool(pickup.get("requires_bloom", false)) and not inventory_manager.has_quest_flag("silent_bloom_found"):
			continue
		if player.global_position.distance_to(pickup.position) < 42.0:
			return pickup
	return {}

func _get_nearby_chest() -> Dictionary:
	var chests := [
		{"id": "sanctum_cache", "room": 0, "position": Vector2(500, 145), "name": "the carved coffer", "reward": "ember_locket"},
		{"id": "root_cache", "room": 1, "position": Vector2(120, 270), "name": "the rootbound chest", "reward": "dusk_focus"},
		{"id": "reliquary_cache", "room": 2, "position": Vector2(470, 210), "name": "the veiled reliquary", "reward": "rootweave_cloak"}
	]
	for chest in chests:
		if int(chest.room) == room_index and not inventory_manager.has_opened_chest(str(chest.id)) and player.global_position.distance_to(chest.position) < 44.0:
			return chest
	return {}

func _near_any_point(points: Array, radius: float) -> bool:
	for point in points:
		if player.global_position.distance_to(point) < radius:
			return true
	return false

func _get_nearby_creature() -> Dictionary:
	for creature in creatures:
		if int(creature.room) == room_index and player.global_position.distance_to(creature.position) < 42.0:
			return creature
	return {}

func _talk_to_creature(creature: Dictionary) -> void:
	_open_creature_dialogue(creature)

func _open_creature_dialogue(creature: Dictionary) -> void:
	var creature_id := str(creature.id)
	if _has_named_ending():
		active_dialogue_id = "epilogue_" + creature_id
		var epilogue_lines := {
			"candle_wisp": "CANDLE WISP: “The ending did not put out the flame. I can keep a light for the road after this one.”",
			"hush_moth": "HUSH MOTH: “The quiet has changed. It is no longer an empty room; it is a place where we can meet.”",
			"rootling": "ROOTLING: “The roots have grown past the last wall. There is room for another story.”",
			"stone_listener": "STONE LISTENER: “I hear the world breathing beyond the final page.”",
			"veil_watcher": "VEIL WATCHER: “The glass no longer hides a door. It shows the road you made.”"
		}
		var options := ["SHARE A NEW MEMORY", "ASK WHAT REMAINS", "LEAVE"]
		dialogue_text.text = str(epilogue_lines.get(creature_id, "A familiar companion waits beyond the ending."))
		for choice_index in range(3):
			dialogue_choice_buttons[choice_index].text = options[choice_index]
			dialogue_choice_buttons[choice_index].visible = true
		dialogue_panel.visible = true
		interact_button.visible = false
		player.velocity = Vector2.ZERO
		player.set_physics_process(false)
		inventory_manager.record_event("epilogue_met_" + creature_id, "Met " + creature_id.replace("_", " ") + " again after the ending.")
		ambience_audio.call("play_sfx", "memory_reveal")
		return
	active_dialogue_id = creature_id
	var already_spoken := inventory_manager.has_quest_flag("dialogue_" + active_dialogue_id)
	var opening_lines := {
		"candle_wisp": "The Candle Wisp leans close. “I keep the warmth of doors that no longer exist.”",
		"hush_moth": "The Hush Moth folds its wings. “Every sound leaves a shadow.”",
		"rootling": "The Rootling taps the floor. “Stone grows slowly when nobody is listening.”",
		"stone_listener": "The Stone Listener turns its head. “I heard this place before it had a name.”",
		"veil_watcher": "The Veil Watcher tilts its mask. “The final reflection is not the final room.”"
	}
	var repeat_lines := {
		"candle_wisp": "The little flame circles once. “You carried the warmth carefully.”",
		"hush_moth": "The Hush Moth flutters. “The quiet path is still here.”",
		"rootling": "The Rootling gives a slow nod. “The roots remember you.”",
		"stone_listener": "The Listener hums a familiar note. “The rain has not stopped.”",
		"veil_watcher": "The Watcher remains still. “The glass is waiting.”"
	}
	var options := {
		"candle_wisp": ["Ask about lost doors", "Ask what the flame remembers", "Leave"],
		"hush_moth": ["Ask about the bells", "Ask about silent paths", "Leave"],
		"rootling": ["Ask about the roots", "Ask about hidden rooms", "Leave"],
		"stone_listener": ["Ask about the rain", "Ask about the archive", "Leave"],
		"veil_watcher": ["Ask about the last reflection", "Ask about the hidden room", "Leave"]
	}
	dialogue_text.text = str(repeat_lines.get(active_dialogue_id, "The presence is quiet.")) if already_spoken else str(opening_lines.get(active_dialogue_id, "A presence watches you."))
	for choice_index in range(3):
		dialogue_choice_buttons[choice_index].text = options[active_dialogue_id][choice_index]
		dialogue_choice_buttons[choice_index].visible = true
	dialogue_choice_buttons[2].text = "LEAVE"
	dialogue_panel.visible = true
	interact_button.visible = false
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	if not already_spoken:
		inventory_manager.record_event("dialogue_" + active_dialogue_id, "First conversation: " + str(creature.name) + ".")
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_sfx", "whisper")

func _choose_dialogue(choice_index: int) -> void:
	if active_dialogue_id.is_empty() or choice_index < 0 or choice_index > 2:
		return
	if active_dialogue_id == "rootkeeper":
		if choice_index == 0:
			inventory_manager.record_event("rootkeeper_companion_refrain", "The Rootkeeper gave each companion one last voice: the Wisp kept warmth, the Moth kept silence, the Rootling kept growth, the Listener kept the first sound, and the Watcher kept the reflection.")
			dialogue_text.text = "CANDLE WISP: “I kept the warmth.”\nHUSH MOTH: “I kept the quiet.”\nROOTLING: “I kept the growing.”\nSTONE LISTENER: “I kept the first sound.”\nVEIL WATCHER: “I kept the reflection.”"
			active_dialogue_id = "rootkeeper_refrain"
			dialogue_choice_buttons[0].visible = false
			dialogue_choice_buttons[1].visible = false
			dialogue_choice_buttons[2].text = "CLOSE"
			return
		if choice_index == 1:
			inventory_manager.record_event("rootkeeper_words", "The Rootkeeper revealed that the five companions were the world's first memories, not its guardians. Their voices shaped the rooms and the wanderer carried the first dawn.")
			dialogue_text.text = "ROOTKEEPER: “The world did not lose its dawn. It forgot how to remember. Five small voices kept it alive until you arrived.”\n\nThe far passage begins to glow."
			active_dialogue_id = "rootkeeper_words_scene"
			dialogue_choice_buttons[0].visible = false
			dialogue_choice_buttons[1].visible = false
			dialogue_choice_buttons[2].text = "CONTINUE"
			ambience_audio.call("play_sfx", "keeper_wake")
			return
		if choice_index == 2:
			if _has_all_hidden_memories():
				inventory_manager.record_event("rootkeeper_secret_vow", "After recovering the three hidden memories, the wanderer promised to carry one unwritten memory beyond the known rooms.")
				dialogue_text.text = "ROOTKEEPER: “You found what even I had hidden. Then take the unwritten memory. It belongs to no room, and to every road still waiting.”"
				active_dialogue_id = "rootkeeper_vow_scene"
				dialogue_choice_buttons[0].visible = false
				dialogue_choice_buttons[1].visible = false
				dialogue_choice_buttons[2].text = "CLOSE"
				ambience_audio.call("play_sfx", "memory_reveal")
				return
			_close_dialogue()
			return
	if active_dialogue_id == "rootkeeper_refrain" or active_dialogue_id == "rootkeeper_words_scene" or active_dialogue_id == "rootkeeper_vow_scene":
		if choice_index == 2:
			_close_dialogue()
		return
	if active_dialogue_id.begins_with("epilogue_"):
		var companion_id := active_dialogue_id.trim_prefix("epilogue_")
		var companion_name := companion_id.replace("_", " ").capitalize()
		if choice_index == 0:
			if inventory_manager.relationship_level(companion_id) < 3:
				inventory_manager.improve_relationship(companion_id, 1)
			inventory_manager.record_event("epilogue_companion_" + companion_id, companion_name + " shared a new memory after the finale. The bond remains alive beyond the ending.")
			var shared_lines := {
				"candle_wisp": "The Wisp leaves a tiny ember in the air: “A beginning can be small and still be real.”",
				"hush_moth": "The Moth folds one silver wing: “I will remember the quiet we made together.”",
				"rootling": "A new root curls around an old stone: “Even endings can grow.”",
				"stone_listener": "The Listener answers with a warm low note: “I will keep listening for your next step.”",
				"veil_watcher": "The Watcher lowers its mask: “There is no final reflection while someone remembers.”"
			}
			dialogue_text.text = str(shared_lines.get(companion_id, "A new memory settles between you."))
		elif choice_index == 1:
			inventory_manager.record_event("epilogue_memory_" + companion_id, companion_name + " revealed a private post-finale memory.")
			var remaining_lines := {
				"candle_wisp": "“The first light was not mine. It was the moment someone decided not to walk alone.”",
				"hush_moth": "“Silence is not absence. It is room for another voice.”",
				"rootling": "“The oldest root points toward a place that has not been named.”",
				"stone_listener": "“Every room keeps one sound for the next visitor.”",
				"veil_watcher": "“The mask was never a face. It was a promise to keep looking.”"
			}
			dialogue_text.text = str(remaining_lines.get(companion_id, "The companion shares one last quiet thought."))
		else:
			_close_dialogue()
			return
		dialogue_choice_buttons[0].visible = false
		dialogue_choice_buttons[1].visible = false
		dialogue_choice_buttons[2].text = "CLOSE"
		return
	if active_dialogue_id == "ending_choice":
		_choose_ending(choice_index)
		return
	if active_dialogue_id == "ending_cinematic":
		_skip_ending_cinematic()
		return
	if choice_index == 2:
		_close_dialogue()
		return
	var creature_names := {
		"candle_wisp": "Candle Wisp",
		"hush_moth": "Hush Moth",
		"rootling": "Rootling",
		"stone_listener": "Stone Listener",
		"veil_watcher": "Veil Watcher"
	}
	var creature_name := str(creature_names.get(active_dialogue_id, "Presence"))
	if choice_index == 0:
		var bond_level := inventory_manager.improve_relationship(active_dialogue_id)
		if bond_level >= 2:
			inventory_manager.record_event("bond_" + active_dialogue_id, creature_name + " has become a trusted companion.")
		var bond_lines := {
			"candle_wisp": "The Wisp drifts beside you. “I will keep one small light for you.”",
			"hush_moth": "The Moth settles nearby. “I can show you where the echoes thin.”",
			"rootling": "A root curls around your boot, then gently lets go.",
			"stone_listener": "The Listener lowers its shoulders. “I will walk at your pace.”",
			"veil_watcher": "The Watcher steps aside. “You may pass when the glass grows quiet.”"
		}
		var trust_suffix := " The bond is now deep enough to follow you." if bond_level >= 2 else " Trust is growing; speak again when you meet."
		dialogue_text.text = str(bond_lines.get(active_dialogue_id, "The presence seems calmer.")) + trust_suffix
	else:
		var clue_lines := {
			"candle_wisp": "“A lost door leaves a warm outline where its hinges used to be.”",
			"hush_moth": "“The bells answer right, then left, then centre.”",
			"rootling": "“A hidden room grows where two corridors forget each other.”",
			"stone_listener": "“The archive mirrors settle centre, right, then left.”",
			"veil_watcher": "“After the mirrors align, seek the seam at the far end. Do not look for a door.”"
		}
		if active_dialogue_id == "veil_watcher":
			inventory_manager.record_event("secret_path_revealed", "The Veil Watcher revealed a passage beyond the Rain Archive mirrors.")
		inventory_manager.record_event("clue_" + active_dialogue_id, "Clue from " + creature_name + ": " + str(clue_lines.get(active_dialogue_id, "A faint clue was shared.")))
		dialogue_text.text = str(clue_lines.get(active_dialogue_id, "A quiet clue was shared."))
	dialogue_choice_buttons[0].visible = false
	dialogue_choice_buttons[1].visible = false
	dialogue_choice_buttons[2].text = "CLOSE"

func _hidden_memory_count() -> int:
	var count := 0
	for flag in ["hidden_memory_wisp", "hidden_memory_moth", "hidden_memory_rootkeeper"]:
		if inventory_manager.has_quest_flag(flag):
			count += 1
	return count

func _has_all_hidden_memories() -> bool:
	return _hidden_memory_count() == 3

func _has_named_ending() -> bool:
	return inventory_manager.has_quest_flag("ending_memory") or inventory_manager.has_quest_flag("ending_release") or inventory_manager.has_quest_flag("ending_secret")

func _open_rootkeeper_dialogue() -> void:
	active_dialogue_id = "rootkeeper"
	finale_emote_kind = "vow"
	finale_emote_time = 4.0
	dialogue_text.text = "ROOTKEEPER: “Five voices brought you here. Now let them speak once more. What do you wish to remember?”"
	dialogue_choice_buttons[0].text = "HEAR FIVE VOICES"
	dialogue_choice_buttons[1].text = "WHY DID THE WORLD FORGET"
	dialogue_choice_buttons[2].text = "THE UNWRITTEN VOW" if _has_all_hidden_memories() else "CLOSE"
	for button in dialogue_choice_buttons:
		button.visible = true
	dialogue_panel.visible = true
	interact_button.visible = false
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	ambience_audio.call("play_sfx", "keeper_wake")

func _open_ending_dialogue() -> void:
	active_dialogue_id = "ending_choice"
	finale_emote_kind = "ending"
	finale_emote_time = 5.0
	var dawn_unlocked := inventory_manager.has_quest_flag("ending_memory")
	var release_unlocked := inventory_manager.has_quest_flag("ending_release")
	var secret_unlocked := inventory_manager.has_quest_flag("ending_secret")
	var secret_available := _has_all_hidden_memories() and inventory_manager.has_quest_flag("rootkeeper_secret_vow")
	for choice_button in dialogue_choice_buttons:
		choice_button.disabled = false
	if dawn_unlocked and release_unlocked and secret_unlocked:
		dialogue_text.text = "All three endings have been written. The gallery can replay each memory whenever you wish."
		dialogue_choice_buttons[0].visible = false
		dialogue_choice_buttons[1].visible = false
		dialogue_choice_buttons[2].text = "CLOSE"
	else:
		dialogue_text.text = "The page remains open. Choose another ending to preserve a different truth."
		dialogue_choice_buttons[0].text = "CARRY THE DAWN" if not dawn_unlocked else "FIRST DAWN · RECORDED"
		dialogue_choice_buttons[1].text = "RETURN THE VOICES" if not release_unlocked else "RETURNING VOICES · RECORDED"
		dialogue_choice_buttons[2].text = "SECRET ENDING" if secret_available and not secret_unlocked else "CLOSE"
		dialogue_choice_buttons[0].disabled = dawn_unlocked
		dialogue_choice_buttons[1].disabled = release_unlocked
		dialogue_choice_buttons[2].disabled = false
		dialogue_choice_buttons[0].visible = true
		dialogue_choice_buttons[1].visible = true
		dialogue_choice_buttons[2].visible = true
	dialogue_panel.visible = true
	interact_button.visible = false
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)

func _choose_ending(choice_index: int) -> void:
	var variant := ""
	if choice_index == 0 and not inventory_manager.has_quest_flag("ending_memory"):
		inventory_manager.record_event("rootbound_ending_complete", "The wanderer carried the first dawn forward, keeping the five companions' memories alive for the next world yet to be found.")
		inventory_manager.record_event("ending_memory", "Ending: The First Dawn — memory is carried forward.")
		variant = "dawn"
	elif choice_index == 1 and not inventory_manager.has_quest_flag("ending_release"):
		inventory_manager.record_event("rootbound_ending_complete", "The wanderer returned the five memories to the world. Their companions became the sounds, roots, lights, and reflections of every room.")
		inventory_manager.record_event("ending_release", "Ending: The Returning Voices — the companions become part of the world again.")
		variant = "release"
	elif choice_index == 2 and not inventory_manager.has_quest_flag("ending_secret") and _has_all_hidden_memories() and inventory_manager.has_quest_flag("rootkeeper_secret_vow"):
		inventory_manager.record_event("rootbound_ending_complete", "The wanderer accepted the Rootkeeper's unwritten vow and carried the hidden memory beyond the ten known rooms.")
		inventory_manager.record_event("ending_secret", "Secret ending: The Unwritten Keeper — a new memory travels beyond the known rooms.")
		variant = "secret"
	else:
		_close_dialogue()
		return
	finale_emote_kind = variant
	ambience_audio.call("set_ending_variant", variant)
	ambience_audio.call("set_ending_harmony", true)
	_start_ending_cinematic(variant)

func _start_ending_cinematic(variant: String) -> void:
	finale_cinematic_active = true
	finale_cinematic_time = 0.0
	finale_cinematic_stage = -1
	finale_emote_kind = variant
	active_dialogue_id = "ending_cinematic"
	dialogue_panel.visible = true
	dialogue_text.text = "THE FIVE LIGHTS\nThe companions gather around the last page."
	dialogue_choice_buttons[0].visible = false
	dialogue_choice_buttons[1].visible = false
	dialogue_choice_buttons[2].visible = true
	dialogue_choice_buttons[2].text = "SKIP SCENE"
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	ambience_audio.call("set_ending_scene_phase", 0)
	ambience_audio.call("play_sfx", "ending")
	inventory_manager.save_game()
	queue_redraw()

func _update_ending_cinematic(delta: float) -> void:
	if not finale_cinematic_active or finale_cinematic_stage >= 6:
		return
	finale_cinematic_time = minf(24.0, finale_cinematic_time + delta)
	var next_stage := mini(6, int(finale_cinematic_time / 4.0))
	if next_stage == finale_cinematic_stage:
		queue_redraw()
		return
	finale_cinematic_stage = next_stage
	ambience_audio.call("set_ending_scene_phase", finale_cinematic_stage)
	var captions := [
		"THE FIVE LIGHTS\nThe companions gather around the last page.",
		"THE ROOTKEEPER\nThe old guardian rises and returns the first promise.",
		"THE WANDERER\nThe mage answers with a light carried through every room.",
		"THE LAST CHOICE\nThe world takes the shape of the ending you chose.",
		"BEYOND THE ROOMS\nThe five voices become a path, not a wall.",
		"DEADONION — CREDITS\nWorld and characters: DEADONION\nThe five voices: Wisp · Moth · Rootling · Listener · Watcher\nThank you for remembering.",
		"JOURNEY COMPLETE\nThe first story is written. The ten rooms remain open, and a new chamber waits beyond the last page."
	]
	if finale_cinematic_stage == 3:
		if finale_emote_kind == "dawn":
			captions[3] = "THE FIRST DAWN\nA warm horizon opens. The mage carries the companions into the next world."
		elif finale_emote_kind == "release":
			captions[3] = "THE RETURNING VOICES\nThe five companions become the living sounds and lights of every room."
		elif finale_emote_kind == "cycle_secret":
			captions[3] = "THE SIXTH LIGHT\nAfter three cycles, the world remembers a path that existed before the first room."
		else:
			captions[3] = "THE UNWRITTEN KEEPER\nA sixth light appears beyond the map, and the Rootkeeper entrusts it to you."
	elif finale_cinematic_stage == 4:
		if finale_emote_kind == "dawn":
			captions[4] = "A ROAD REMEMBERED\nThe first dawn travels with you. The five voices remain close."
		elif finale_emote_kind == "release":
			captions[4] = "THE WORLD REMEMBERS\nThe companions return to the rooms, and their kindness remains."
		elif finale_emote_kind == "cycle_secret":
			captions[4] = "BEYOND EVERY CYCLE\nThe six lights become a new beginning, and the old worlds finally rest."
		else:
			captions[4] = "BEYOND THE LAST PAGE\nThe unwritten memory begins a story no room can contain."
	dialogue_text.text = captions[finale_cinematic_stage]
	dialogue_choice_buttons[2].text = "SKIP TO CREDITS" if finale_cinematic_stage < 5 else ("SKIP TO END" if finale_cinematic_stage == 5 else "RETURN TO WORLD")
	queue_redraw()

func _skip_ending_cinematic() -> void:
	if finale_cinematic_stage < 5:
		finale_cinematic_time = 20.0
		_update_ending_cinematic(0.0)
	elif finale_cinematic_stage == 5:
		finale_cinematic_time = 24.0
		_update_ending_cinematic(0.0)
	else:
		_finish_ending_cinematic()

func _finish_ending_cinematic() -> void:
	finale_cinematic_active = false
	inventory_manager.record_event("ending_credits_seen", "Watched or skipped the ending credits and reached the completion screen.")
	if finale_emote_kind == "cycle_secret":
		inventory_manager.record_event("sixth_light_scene_seen", "The Sixth Light cinematic was witnessed in the hidden sanctum.")
	inventory_manager.save_game()
	ambience_audio.call("set_ending_scene_phase", 0)
	_close_dialogue()
	message_label.text = "JOURNEY COMPLETE — " + ("the sixth light has joined the archive." if finale_emote_kind == "cycle_secret" else "the Afterglow Chamber is now open.")
	_open_postgame_menu()
	queue_redraw()

func _replay_memory(memory_id: String) -> void:
	if not inventory_manager.has_quest_flag(memory_id):
		return
	var memory_lines := {
		"hidden_memory_wisp": "CANDLE WISP — FIRST WARMTH\nA tiny flame remembers the first dark. It did not promise to defeat the night; it promised to stay beside someone in it.",
		"hidden_memory_moth": "HUSH MOTH — FIRST SILENCE\nBefore the bells, there was a quiet gentle enough for every lost voice to rest inside it.",
		"hidden_memory_rootkeeper": "ROOTKEEPER — FIRST PROMISE\nBefore the rooms existed, the Rootkeeper promised that no memory would have to remain alone."
	}
	active_dialogue_id = "memory_replay"
	dialogue_text.text = str(memory_lines.get(memory_id, "This memory is not yet recorded."))
	dialogue_choice_buttons[0].visible = false
	dialogue_choice_buttons[1].visible = false
	dialogue_choice_buttons[2].visible = true
	dialogue_choice_buttons[2].text = "CLOSE"
	dialogue_panel.visible = true
	player.set_physics_process(false)
	ambience_audio.call("play_sfx", "memory_reveal")

func _close_dialogue() -> void:
	if is_instance_valid(dialogue_panel):
		dialogue_panel.visible = false
	active_dialogue_id = ""
	if is_instance_valid(player):
		player.set_physics_process(true)
	if postgame_return_after_dialogue:
		postgame_return_after_dialogue = false
		_open_postgame_menu()

func _try_room_interaction() -> bool:
	var pos: Vector2 = player.global_position
	if room_index == 11:
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(10)
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if _all_ngplus_companion_quests_complete():
				_change_room(12)
			else:
				message_label.text = "Five companion trials remain. The orchard is still folded."
			return true
		var moth_runes := [Vector2(190, 180), Vector2(220, 180), Vector2(250, 180)]
		for rune_index in range(moth_runes.size()):
			if pos.distance_to(moth_runes[rune_index]) < 19.0:
				_advance_ngplus_moth_trial(rune_index)
				return true
		var companion_points := [Vector2(120, 180), Vector2(220, 180), Vector2(320, 180), Vector2(420, 180), Vector2(520, 180)]
		var companion_ids := ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]
		for companion_index in range(companion_points.size()):
			if companion_index == 1:
				continue
			if pos.distance_to(companion_points[companion_index]) < 32.0:
				_complete_ngplus_companion_trial(companion_ids[companion_index])
				return true
		return false
	if room_index == 12:
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(11)
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("ngplus_mirror_gate"):
				_change_room(13)
			else:
				message_label.text = "The three mirrors have not aligned."
			return true
		var mirror_points := [Vector2(200, 190), Vector2(320, 190), Vector2(440, 190)]
		for mirror_index in range(mirror_points.size()):
			if pos.distance_to(mirror_points[mirror_index]) < 34.0:
				if inventory_manager.has_quest_flag("ngplus_mirror_gate"):
					message_label.text = "The orchard mirrors hold their shared reflection."
					return true
				var mirror_sequence := [2, 0, 1]
				var progress := int(inventory_manager.puzzle_states.get("ngplus_mirror_sequence", 0))
				if mirror_index == mirror_sequence[clampi(progress, 0, 2)]:
					progress += 1
					inventory_manager.puzzle_states["ngplus_mirror_sequence"] = progress
					inventory_manager.save_game()
					message_label.text = "A mirror remembers another world. %d / 3" % progress
					ambience_audio.call("play_sfx", "mirror")
					if progress >= 3:
						inventory_manager.record_event("ngplus_mirror_gate", "The Mirror Orchard aligned its three reflections and opened the Heart of Afterglow.")
				else:
					inventory_manager.puzzle_states["ngplus_mirror_sequence"] = 0
					inventory_manager.save_game()
					message_label.text = "The orchard forgets the sequence. Begin again."
				queue_redraw()
				return true
		return false
	if room_index == 14:
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("sixth_light_scene_seen"):
				_change_room(15)
			else:
				message_label.text = "The three sealed arenas wait beyond the Sixth Light."
			return true
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(13)
			return true
		if pos.distance_to(Vector2(320, 180)) < 56.0 and inventory_manager.has_quest_flag("ending_cycle_secret"):
			postgame_panel.visible = false
			finale_emote_kind = "cycle_secret"
			_start_ending_cinematic("cycle_secret")
		return true
	if room_index >= 18 and room_index <= 20:
		if pos.distance_to(Vector2(320, 300)) < 48.0:
			_change_room(15 + room_index - 18)
			return true
		if pos.distance_to(Vector2(320, 245)) < 46.0:
			_complete_post_arena_trial(room_index)
			return true
		var rune_points := _post_arena_rune_points(room_index)
		for rune_index in range(rune_points.size()):
			if pos.distance_to(rune_points[rune_index]) < 30.0:
				_advance_post_arena_trial(room_index, rune_index)
				return true
		return true
	if room_index >= 15 and room_index <= 17:
		if pos.distance_to(Vector2(320, 90)) < 42.0:
			if inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
				_change_room(18 + room_index - 15)
			else:
				message_label.text = "The hidden chamber answers only after victory."
			return true
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(14 if room_index == 15 else room_index - 1)
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
				_change_room(room_index + 1 if room_index < 17 else 14)
			else:
				message_label.text = "The arena seal remains closed. Defeat its keeper first."
			return true
		if pos.distance_to(Vector2(320, 220)) < 40.0:
			var claimed_any := false
			var normal_pending := "arena_reward_pending_" + _arena_boss_reward()
			if inventory_manager.has_quest_flag(normal_pending) and inventory_manager.add_item(_arena_boss_reward()):
				inventory_manager.record_event("arena_reward_" + _arena_boss_reward(), "Victory relic claimed: " + inventory_manager.item_name(_arena_boss_reward()) + ".")
				claimed_any = true
			var perfect_key := "arena_perfect_reward_pending_" + str(room_index)
			var perfect_reward := str(inventory_manager.puzzle_states.get(perfect_key, ""))
			if not perfect_reward.is_empty() and inventory_manager.add_item(perfect_reward):
				inventory_manager.puzzle_states.erase(perfect_key)
				inventory_manager.record_event("arena_perfect_reward_claimed_" + str(room_index), "Flawless keepsake claimed: " + inventory_manager.item_name(perfect_reward) + ".")
				claimed_any = true
			if claimed_any:
				message_label.text = "ARENA KEEPSAKE CLAIMED."
				_update_inventory_ui()
			else:
				message_label.text = "No waiting keepsake, or make room in your satchel first."
			inventory_manager.save_game()
			return true
		return true
	if room_index == 13:
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(12)
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("ending_cycle_secret"):
				_change_room(14)
			else:
				message_label.text = "A sixth doorway waits beyond three cycles, every companion vow and the Guardian’s final memory."
			return true
		var boss_points := [Vector2(200, 220), Vector2(320, 220), Vector2(440, 220)]
		for boss_index in range(boss_points.size()):
			if pos.distance_to(boss_points[boss_index]) < 34.0:
				if inventory_manager.has_quest_flag("ngplus_boss_complete"):
					message_label.text = "The guardian rests. Its crown remains yours."
					return true
				var sequence: Array = _ngplus_boss_sequence()
				var progress := int(inventory_manager.puzzle_states.get("ngplus_boss_sequence", 0))
				if boss_index == int(sequence[clampi(progress, 0, sequence.size() - 1)]):
					progress += 1
					inventory_manager.puzzle_states["ngplus_boss_sequence"] = progress
					inventory_manager.save_game()
					message_label.text = "The guardian answers the memory. %d / %d" % [progress, sequence.size()]
					ambience_audio.call("play_sfx", "fivefold")
					if progress >= sequence.size():
						inventory_manager.record_event("ngplus_boss_complete", "The Afterglow guardian was resolved through the five companions shared memory. The Afterglow Crown and a cycle reward were recorded.")
						_sync_bestiary_trophies()
						_unlock_bestiary_origin("afterglow_guardian")
						if journal_panel.visible and journal_page == "bestiary":
							_update_journal_ui()
						inventory_manager.record_event("ngplus_reward_cycle_" + str(inventory_manager.new_game_plus_cycle()), "New Game+ cycle reward: the Afterglow Crown was earned.")
						inventory_manager.puzzle_states["ngplus_crown_unlocked"] = true
						guardian_transformation_time = 0.0
						inventory_manager.puzzle_states["ngplus_reward_shards"] = int(inventory_manager.puzzle_states.get("ngplus_reward_shards", 0)) + 1
						inventory_manager.save_game()
						message_label.text = "THE AFTERGLOW SHEDS ITS OLD FORM. THE LAST LIGHT REMAINS — THE CROWN IS YOURS."
						guardian_ascension_cinematic_time = 7.5
						guardian_ascension_started = true
						if is_instance_valid(ambience_audio):
							ambience_audio.call("set_guardian_ascension", true)
							ambience_audio.call("play_sfx", "guardian_ascension")
						_try_unlock_cycle_secret_ending()
				else:
					inventory_manager.puzzle_states["ngplus_boss_sequence"] = 0
					inventory_manager.save_game()
					message_label.text = "The guardian's memory scatters. Its pattern begins again."
					ambience_audio.call("play_sfx", "mirror")
				queue_redraw()
				return true
		return false
	if room_index == 1 and pos.distance_to(Vector2(60, 300)) < 48.0:
		_change_room(3)
		return true
	if room_index == 3:
		var bell_points := [Vector2(200, 210), Vector2(320, 210), Vector2(440, 210)]
		for bell_index in range(bell_points.size()):
			if pos.distance_to(bell_points[bell_index]) < 38.0:
				if inventory_manager.has_quest_flag("gallery_puzzle_solved"):
					message_label.text = "The three bells hold a steady harmony."
					return true
				var expected: int = [2, 0, 1][clampi(gallery_progress, 0, 2)]
				if bell_index == expected:
					gallery_progress += 1
					inventory_manager.puzzle_states["echo_gallery"] = gallery_progress
					inventory_manager.save_game()
					message_label.text = "A clear note answers. %d / 3" % gallery_progress
					if gallery_progress >= 3:
						inventory_manager.record_event("gallery_puzzle_solved", "The Echo Gallery bells were sounded in the right sequence.")
						message_label.text = "The far arch opens. The Rain Archive is awake."
				else:
					gallery_progress = 0
					inventory_manager.puzzle_states["echo_gallery"] = 0
					inventory_manager.save_game()
					message_label.text = "The notes fall out of tune. The sequence begins again."
				if is_instance_valid(ambience_audio):
					ambience_audio.call("play_sfx", "bell")
				queue_redraw()
				return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("gallery_puzzle_solved"):
				_change_room(4)
			else:
				message_label.text = "Three bells: right, left, centre."
			return true
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(1)
			return true
	if room_index == 4 and pos.distance_to(Vector2(580, 300)) < 48.0:
		if inventory_manager.has_quest_flag("archive_puzzle_solved") and inventory_manager.has_quest_flag("secret_path_revealed"):
			_change_room(5)
		else:
			message_label.text = "The seam is only visible to someone who knows what to seek."
		return true
	if room_index == 4:
		var mirror_points := [Vector2(200, 190), Vector2(320, 190), Vector2(440, 190)]
		for mirror_index in range(mirror_points.size()):
			if pos.distance_to(mirror_points[mirror_index]) < 38.0:
				if inventory_manager.has_quest_flag("archive_puzzle_solved"):
					message_label.text = "The mirrors now reflect the same quiet sky."
					return true
				var expected_mirror: int = [1, 2, 0][clampi(archive_progress, 0, 2)]
				if mirror_index == expected_mirror:
					archive_progress += 1
					inventory_manager.puzzle_states["rain_archive"] = archive_progress
					inventory_manager.save_game()
					message_label.text = "A reflection settles. %d / 3" % archive_progress
					if archive_progress >= 3:
						inventory_manager.record_event("archive_puzzle_solved", "The Rain Archive mirrors aligned and revealed an old field note.")
						inventory_manager.record_event("archive_revelation", "The last mirror showed a room that has not been built yet.")
						message_label.text = "The final reflection reveals a new journal entry."
				else:
					archive_progress = 0
					inventory_manager.puzzle_states["rain_archive"] = 0
					inventory_manager.save_game()
					message_label.text = "The reflections scatter. Try another sequence."
				if is_instance_valid(ambience_audio):
					ambience_audio.call("play_sfx", "mirror")
				queue_redraw()
				return true
		if pos.distance_to(Vector2(320, 65)) < 58.0:
			_change_room(3)
			return true
	if room_index == 5:
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(4)
			return true
		if pos.distance_to(Vector2(580, 300)) < 42.0:
			if inventory_manager.has_quest_flag("root_hollow_fivefold_solved"):
				_change_room(6)
			else:
				message_label.text = "Fivefold harmony is needed to open the root arch."
			return true
		if pos.distance_to(Vector2(320, 180)) < 45.0:
			if not inventory_manager.has_quest_flag("silent_bloom_found"):
				inventory_manager.record_event("silent_bloom_found", "A silent flower opened only when all the mirrors agreed. Its petals held the outline of an unknown place.")
				message_label.text = "The silent bloom opens without making a sound."
				ambience_audio.call("play_sfx", "secret")
			else:
				message_label.text = "The bloom holds a little light for the next wanderer."
			queue_redraw()
			return true
		if pos.distance_to(Vector2(580, 140)) < 36.0:
			var bonds_ready := inventory_manager.relationship_level("rootling") >= 2 and inventory_manager.relationship_level("hush_moth") >= 2
			if inventory_manager.has_quest_flag("silent_bloom_found") and bonds_ready:
				inventory_manager.record_event("conservatory_secret_open", "The Rootling steadied the old roots while the Hush Moth found the quiet hinge. A hidden alcove opened in the Silent Conservatory.")
				message_label.text = "Two quiet friends reveal a hidden garden alcove."
				ambience_audio.call("play_sfx", "secret")
			else:
				message_label.text = "The living wall waits for the Rootling and Hush Moth to trust you."
			queue_redraw()
			return true
		if inventory_manager.has_quest_flag("conservatory_secret_open"):
			var root_trial := int(inventory_manager.puzzle_states.get("root_hollow_chorus", 0))
			if pos.distance_to(Vector2(485, 260)) < 38.0:
				if inventory_manager.relationship_level("rootling") < 2 or inventory_manager.relationship_level("hush_moth") < 2:
					message_label.text = "The two companions must trust you before their song can join."
				elif root_trial == 0:
					inventory_manager.puzzle_states["root_hollow_chorus"] = 1
					inventory_manager.save_game()
					message_label.text = "Rootling answers. Living roots form the first half of a bridge."
					ambience_audio.call("play_sfx", "root_ward")
				else:
					message_label.text = "The Root Ward is already holding the first note."
				queue_redraw()
				return true
			if pos.distance_to(Vector2(555, 260)) < 38.0:
				if inventory_manager.relationship_level("rootling") < 2 or inventory_manager.relationship_level("hush_moth") < 2:
					message_label.text = "The two companions must trust you before their song can join."
				elif root_trial == 2:
					message_label.text = "The Root Ward and Echo Chime remain in harmony."
				elif root_trial == 1:
					inventory_manager.puzzle_states["root_hollow_chorus"] = 2
					inventory_manager.save_game()
					inventory_manager.record_event("root_hollow_chorus_solved", "The Rootling raised a living bridge and the Hush Moth completed its shape with a note of silver silence.")
					message_label.text = "The Root Ward and Echo Chime join. Two keepsakes awaken."
					ambience_audio.call("play_sfx", "chorus")
				else:
					inventory_manager.puzzle_states["root_hollow_chorus"] = 0
					inventory_manager.save_game()
					message_label.text = "The Hush Moth's note needs the Rootling's ward first."
					ambience_audio.call("play_sfx", "moth_echo")
				queue_redraw()
				return true
		if inventory_manager.has_quest_flag("root_hollow_chorus_solved"):
			var glass_points := [Vector2(480, 120), Vector2(520, 120), Vector2(560, 120)]
			for glass_index in range(glass_points.size()):
				if pos.distance_to(glass_points[glass_index]) < 30.0:
					if inventory_manager.has_quest_flag("root_hollow_memory_solved"):
						message_label.text = "The three glass leaves hold their final chord."
						return true
					var glass_sequence := [2, 0, 1]
					var glass_progress := int(inventory_manager.puzzle_states.get("root_hollow_glass", 0))
					if glass_index == glass_sequence[clampi(glass_progress, 0, 2)]:
						glass_progress += 1
						inventory_manager.puzzle_states["root_hollow_glass"] = glass_progress
						inventory_manager.save_game()
						message_label.text = "A glass leaf sings. %d / 3" % glass_progress
						ambience_audio.call("play_sfx", "secret_chime")
						if glass_progress >= 3:
							inventory_manager.record_event("root_hollow_memory_solved", "The three glass leaves answered right, left, centre. The Silver Fern Heart and Hush Bell Fragment emerged from the final chord.")
							message_label.text = "The final chord reveals two hidden keepsakes."
							ambience_audio.call("play_sfx", "glass_chorus")
					else:
						inventory_manager.puzzle_states["root_hollow_glass"] = 0
						inventory_manager.save_game()
						message_label.text = "The glass leaves fall silent. The sequence begins again."
						ambience_audio.call("play_sfx", "mirror")
					queue_redraw()
					return true
		if inventory_manager.has_quest_flag("root_hollow_memory_solved"):
			var trusted_companions := 0
			for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
				if inventory_manager.relationship_level(companion_id) >= 2:
					trusted_companions += 1
			var concord_points := [Vector2(480, 175), Vector2(520, 175), Vector2(560, 175)]
			for concord_index in range(concord_points.size()):
				if pos.distance_to(concord_points[concord_index]) < 30.0:
					if trusted_companions < 3:
						message_label.text = "The Fivefold Concordance needs three trusted companions."
					elif inventory_manager.has_quest_flag("root_hollow_fivefold_solved"):
						message_label.text = "Five voices rest together in the Root Hollow."
					else:
						var concord_sequence := [1, 2, 0]
						var concord_progress := int(inventory_manager.puzzle_states.get("root_hollow_fivefold", 0))
						if concord_index == concord_sequence[clampi(concord_progress, 0, 2)]:
							concord_progress += 1
							inventory_manager.puzzle_states["root_hollow_fivefold"] = concord_progress
							inventory_manager.save_game()
							message_label.text = "A companion answers the shared call. %d / 3" % concord_progress
							ambience_audio.call("play_sfx", "fivefold")
							if concord_progress >= 3:
								inventory_manager.record_event("root_hollow_fivefold_solved", "Three trusted companions joined their distinct gifts in the Fivefold Concordance. The Hollow now carries a living harmony.")
								message_label.text = "The Fivefold Concordance awakens two final keepsakes."
								ambience_audio.call("set_secret_harmony", true)
						else:
							inventory_manager.puzzle_states["root_hollow_fivefold"] = 0
							inventory_manager.save_game()
							message_label.text = "The voices arrive out of order. Listen, then begin again."
							ambience_audio.call("play_sfx", "mirror")
					queue_redraw()
					return true
	if room_index == 6:
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(5)
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("root_observatory_concordance"):
				_change_room(7)
			else:
				message_label.text = "The First Dawn Vault needs the Starroot Lens and all five trusted companions."
			return true
		if pos.distance_to(Vector2(320, 280)) < 44.0 and inventory_manager.has_item("starroot_lens"):
			var all_five_trusted := true
			for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
				if inventory_manager.relationship_level(companion_id) < 2:
					all_five_trusted = false
			if not all_five_trusted:
				message_label.text = "The Lens needs five trusted voices. Find and befriend every companion."
			else:
				inventory_manager.record_event("root_observatory_concordance", "All five companions answered the Starroot Lens together. Their shared ability, Concordance Pulse, opened the First Dawn Vault.")
				concordance_pulse_time = 10.0
				concordance_animation_time = 0.0
				message_label.text = "CONCORDANCE PULSE — five companions join their light. The final vault opens."
				ambience_audio.call("play_sfx", "fivefold")
				ambience_audio.call("set_final_harmony", true)
			queue_redraw()
			return true
		var observatory_points := [Vector2(200, 210), Vector2(320, 210), Vector2(440, 210)]
		for pillar_index in range(observatory_points.size()):
			if pos.distance_to(observatory_points[pillar_index]) < 34.0:
				if inventory_manager.has_quest_flag("root_observatory_resonance"):
					message_label.text = "The star-root pillars keep their shared tone."
					return true
				var observatory_sequence := [0, 2, 1]
				var observatory_progress := int(inventory_manager.puzzle_states.get("root_observatory_echo", 0))
				if pillar_index == observatory_sequence[clampi(observatory_progress, 0, 2)]:
					observatory_progress += 1
					inventory_manager.puzzle_states["root_observatory_echo"] = observatory_progress
					inventory_manager.save_game()
					message_label.text = "A distant star answers. %d / 3" % observatory_progress
					ambience_audio.call("play_sfx", "star_echo")
					if observatory_progress >= 3:
						inventory_manager.record_event("root_observatory_resonance", "The Rootbound Observatory answered the sequence left, right, centre. A Starroot Lens appeared beneath the silent astrolabe.")
						message_label.text = "The observatory opens its hidden eye. A keepsake appears."
				else:
					inventory_manager.puzzle_states["root_observatory_echo"] = 0
					inventory_manager.save_game()
					message_label.text = "The star tones scatter. Listen and begin again."
					ambience_audio.call("play_sfx", "mirror")
				queue_redraw()
				return true
	if room_index == 7:
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("rootbound_final_chord"):
				_change_room(8)
			else:
				message_label.text = "The three memories must answer before the Keeper’s Wake can open."
			return true
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(6)
			return true
		var final_points := [Vector2(200, 175), Vector2(320, 175), Vector2(440, 175)]
		for memory_index in range(final_points.size()):
			if pos.distance_to(final_points[memory_index]) < 34.0:
				if inventory_manager.has_quest_flag("rootbound_final_chord"):
					message_label.text = "The three memories hold the first dawn."
					return true
				var final_sequence := [1, 0, 2]
				var final_progress := int(inventory_manager.puzzle_states.get("rootbound_final_chord", 0))
				if memory_index == final_sequence[clampi(final_progress, 0, 2)]:
					final_progress += 1
					inventory_manager.puzzle_states["rootbound_final_chord"] = final_progress
					inventory_manager.save_game()
					message_label.text = "A memory returns. %d / 3" % final_progress
					ambience_audio.call("play_sfx", "star_echo")
					if final_progress >= 3:
						inventory_manager.record_event("rootbound_final_chord", "The First Dawn Vault's memories answered centre, left, right. The Last Star Fragment emerged from the quiet altar.")
						message_label.text = "The final chord reveals the Last Star Fragment."
						ambience_audio.call("play_sfx", "final_chord")
				else:
					inventory_manager.puzzle_states["rootbound_final_chord"] = 0
					inventory_manager.save_game()
					message_label.text = "The memories scatter. Begin the chord again."
					ambience_audio.call("play_sfx", "mirror")
				queue_redraw()
				return true
	if room_index == 7:
		var vault_memories := [Vector2(130, 125), Vector2(510, 125)]
		var vault_flags := ["hidden_memory_wisp", "hidden_memory_moth"]
		for memory_index in range(vault_memories.size()):
			if pos.distance_to(vault_memories[memory_index]) < 28.0:
				if inventory_manager.has_quest_flag(vault_flags[memory_index]):
					message_label.text = "This memory has already been recovered."
				elif inventory_manager.has_quest_flag("rootbound_final_chord"):
					inventory_manager.record_event(vault_flags[memory_index], "Recovered a hidden memory in the First Dawn Vault: " + ("the Candle Wisp's first warmth." if memory_index == 0 else "the Hush Moth's first silence."))
					message_label.text = "A hidden memory answers. %d / 3" % _hidden_memory_count()
					ambience_audio.call("play_sfx", "memory_reveal")
				else:
					message_label.text = "The memory is still sealed behind the final chord."
				queue_redraw()
				return true
	if room_index == 8:
		if pos.distance_to(Vector2(320, 285)) < 28.0:
			if inventory_manager.has_quest_flag("hidden_memory_rootkeeper"):
				message_label.text = "The Rootkeeper’s oldest promise has already returned."
			elif inventory_manager.has_quest_flag("rootkeeper_trial_solved"):
				inventory_manager.record_event("hidden_memory_rootkeeper", "Recovered the Rootkeeper's hidden memory: the first promise made before the rooms existed.")
				message_label.text = "The Rootkeeper’s oldest promise returns. %d / 3" % _hidden_memory_count()
				ambience_audio.call("play_sfx", "memory_reveal")
			else:
				message_label.text = "The hidden promise waits for the five seals."
			queue_redraw()
			return true
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(7)
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if inventory_manager.has_quest_flag("rootkeeper_words"):
				_change_room(9)
			else:
				message_label.text = "The Rootkeeper must speak before the final passage opens."
			return true
		if pos.distance_to(Vector2(320, 126)) < 42.0:
			if inventory_manager.has_quest_flag("rootkeeper_trial_solved"):
				_open_rootkeeper_dialogue()
			else:
				message_label.text = "ROOTKEEPER — Let each remembered voice answer in its own time."
			return true
		var seal_points := [Vector2(160, 210), Vector2(240, 210), Vector2(320, 210), Vector2(400, 210), Vector2(480, 210)]
		for seal_index in range(seal_points.size()):
			if pos.distance_to(seal_points[seal_index]) < 30.0:
				if inventory_manager.has_quest_flag("rootkeeper_trial_solved"):
					message_label.text = "The five seals remember their answer."
					return true
				var trusted_count := 0
				for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
					if inventory_manager.relationship_level(companion_id) >= 2:
						trusted_count += 1
				if trusted_count < 5:
					message_label.text = "Every companion must be Trusted before the five seals can answer."
					return true
				var trial_sequence := [0, 2, 4, 1, 3]
				var trial_progress := int(inventory_manager.puzzle_states.get("rootkeeper_trial", 0))
				if seal_index == trial_sequence[clampi(trial_progress, 0, 4)]:
					trial_progress += 1
					inventory_manager.puzzle_states["rootkeeper_trial"] = trial_progress
					inventory_manager.save_game()
					message_label.text = "A companion’s memory answers. %d / 5" % trial_progress
					ambience_audio.call("play_sfx", "star_echo")
					if trial_progress >= 5:
						inventory_manager.record_event("rootkeeper_trial_solved", "All five companion seals answered in sequence. The Rootkeeper’s mask opened, revealing a quiet face made of remembered light.")
						message_label.text = "THE FIVEFOLD TRIAL IS COMPLETE. The Rootkeeper stirs."
						ambience_audio.call("play_sfx", "keeper_wake")
				else:
					inventory_manager.puzzle_states["rootkeeper_trial"] = 0
					inventory_manager.save_game()
					message_label.text = "The five voices lose their order. Begin again."
					ambience_audio.call("play_sfx", "mirror")
				queue_redraw()
				return true
	if room_index == 9:
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(8)
			return true
		if pos.distance_to(Vector2(320, 220)) < 48.0:
			_open_ending_dialogue()
			return true
		if pos.distance_to(Vector2(580, 300)) < 48.0:
			if _has_named_ending():
				_change_room(10)
			else:
				message_label.text = "The final door waits for a completed ending."
			return true
	if room_index == 10:
		if pos.distance_to(Vector2(580, 300)) < 48.0 and bool(inventory_manager.puzzle_states.get("ngplus_active", false)):
			_change_room(11)
			return true
		if pos.distance_to(Vector2(60, 300)) < 48.0:
			_change_room(9)
			return true
		var afterglow_points := [Vector2(180, 145), Vector2(320, 145), Vector2(460, 145)]
		for light_index in range(afterglow_points.size()):
			if pos.distance_to(afterglow_points[light_index]) < 34.0:
				if inventory_manager.has_quest_flag("afterglow_trial_echo"):
					message_label.text = "The three afterglow lights already remember their order."
					return true
				var sequence := [2, 0, 1]
				var progress := int(inventory_manager.puzzle_states.get("afterglow_trial_sequence", 0))
				if light_index == sequence[clampi(progress, 0, 2)]:
					progress += 1
					inventory_manager.puzzle_states["afterglow_trial_sequence"] = progress
					inventory_manager.save_game()
					message_label.text = "A distant light answers. %d / 3" % progress
					ambience_audio.call("play_sfx", "star_echo")
					if progress >= 3:
						inventory_manager.record_event("afterglow_trial_echo", "The three Afterglow lights answered right, left, centre. The first secret trial is complete.")
						message_label.text = "TRIAL I COMPLETE — the page gains a new line."
				else:
					inventory_manager.puzzle_states["afterglow_trial_sequence"] = 0
					inventory_manager.save_game()
					message_label.text = "The lights lose their order. Begin the sequence again."
					ambience_audio.call("play_sfx", "mirror")
				queue_redraw()
				return true
		if pos.distance_to(Vector2(320, 250)) < 42.0:
			var devoted_count := 0
			for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
				if inventory_manager.relationship_level(companion_id) >= 3:
					devoted_count += 1
			if not inventory_manager.has_quest_flag("afterglow_trial_echo"):
				message_label.text = "The first three lights must answer before this trial."
			elif devoted_count < 3:
				message_label.text = "Three companions must become Devoted. Speak with them after the ending."
			else:
				inventory_manager.record_event("afterglow_trial_bonds", "Three Devoted companions joined their memories in the Afterglow Chamber. The second secret trial is complete.")
				message_label.text = "TRIAL II COMPLETE — five echoes gather around the page."
				ambience_audio.call("play_sfx", "fivefold")
			queue_redraw()
			return true
		if pos.distance_to(Vector2(320, 190)) < 42.0:
			var endings_complete := inventory_manager.has_quest_flag("ending_memory") and inventory_manager.has_quest_flag("ending_release") and inventory_manager.has_quest_flag("ending_secret")
			var final_trial_ready := inventory_manager.has_quest_flag("afterglow_trial_echo") and inventory_manager.has_quest_flag("afterglow_trial_bonds") and endings_complete and _has_all_hidden_memories()
			if final_trial_ready and not inventory_manager.has_quest_flag("afterglow_trial_final"):
				inventory_manager.record_event("afterglow_trial_final", "The final page accepted all three endings, all hidden memories and the companions' joined devotion. The last Afterglow trial is complete.")
				dialogue_text.text = "THE AFTERGLOW PAGE\nAll three endings have been written. Every hidden memory has returned. The five companions stand together beyond the last page. The final trial is complete."
			elif not inventory_manager.has_quest_flag("afterglow_trial_echo") or not inventory_manager.has_quest_flag("afterglow_trial_bonds"):
				dialogue_text.text = "THE AFTERGLOW PAGE\nThe page remembers every ending, but its last line waits for the three lights and the devoted echoes."
			else:
				dialogue_text.text = "THE AFTERGLOW PAGE\nThe world remembers every ending, but none of them closes the road. The five lights remain in the margins, waiting for another story."
			active_dialogue_id = "afterglow_page"
			dialogue_choice_buttons[0].visible = false
			dialogue_choice_buttons[1].visible = false
			dialogue_choice_buttons[2].visible = true
			dialogue_choice_buttons[2].text = "CLOSE"
			dialogue_panel.visible = true
			player.set_physics_process(false)
			inventory_manager.record_event("afterglow_page_read", "Read the final page in the Afterglow Chamber.")
			return true
	return false

func _try_interact() -> void:
	if room_index == 20 and inventory_manager.has_quest_flag("secret_ending_fourth_complete") and player.global_position.distance_to(Vector2(320, 86)) < 48.0:
		_change_room(21)
		return
	if room_index == 21:
		if player.global_position.distance_to(Vector2(320, 326)) < 46.0:
			_change_room(20)
			return
		if player.global_position.distance_to(Vector2(320, 116)) < 48.0:
			_interact_first_witness()
			return
		var trial_points := [Vector2(180, 218), Vector2(320, 218), Vector2(460, 218)]
		for rune_index in range(trial_points.size()):
			if player.global_position.distance_to(trial_points[rune_index]) < 30.0:
				_advance_unwritten_trial(rune_index)
				return
		message_label.text = "The Witness waits at the centre. The three memory runes are farther ahead."
		return
	var nearby_creature := _get_nearby_creature()
	if not nearby_creature.is_empty():
		_talk_to_creature(nearby_creature)
		return
	if _try_room_interaction():
		return
	var pickup := _get_nearby_pickup()
	if not pickup.is_empty():
		var item_id := str(pickup.id)
		if inventory_manager.add_item(item_id):
			inventory_manager.record_event("relic_" + item_id, "Recovered: " + inventory_manager.item_name(item_id) + ".")
			message_label.text = "Added: " + inventory_manager.item_name(item_id)
			if is_instance_valid(ambience_audio):
				var pickup_cue := "secret_chime" if item_id == "rootheart_lantern" or item_id == "mothsong_spindle" or item_id == "nightroot_crown" or item_id == "first_dawn_seed" or item_id == "last_star_fragment" else "pickup"
				ambience_audio.call("play_sfx", pickup_cue)
			_update_inventory_ui()
			queue_redraw()
		else:
			message_label.text = "Your satchel is full."
		return
	var chest := _get_nearby_chest()
	if not chest.is_empty():
		var reward := str(chest.reward)
		if inventory_manager.add_item(reward):
			inventory_manager.mark_chest_opened(str(chest.id))
			inventory_manager.record_event("chest_" + str(chest.id), "Opened " + str(chest.name) + " and recovered " + inventory_manager.item_name(reward) + ".")
			message_label.text = "Found: " + inventory_manager.item_name(reward)
			if is_instance_valid(ambience_audio):
				ambience_audio.call("play_sfx", "pickup")
			_update_inventory_ui()
			queue_redraw()
		else:
			message_label.text = "Satchel full — make room before opening it."
		return
	if room_index == 0 and player.global_position.distance_to(Vector2(320, 220)) < 54.0 and not altar_used:
		altar_used = true
		inventory_manager.altar_used = true
		inventory_manager.save_game()
		inventory_manager.record_event("altar_awakened", "The forgotten altar answered with a quiet pulse.")
		message_label.text = "The runes awaken. A quiet pulse answers."
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "bell")
		queue_redraw()
	elif room_index == 1 and player.global_position.distance_to(Vector2(580, 300)) < 48.0 and inventory_manager.secret_unlocked:
		_change_room(2)
	elif room_index < 7 and player.global_position.distance_to(Vector2(320, 65)) < 58.0:
		_change_room(1 if room_index == 2 else 1 - room_index)

func _advance_ngplus_moth_trial(rune_index: int) -> void:
	if inventory_manager.has_quest_flag("ngplus_companion_hush_moth"):
		message_label.text = "Hush Moth's three-wing memory is already restored."
		return
	var sequence := [2, 0, 1]
	var progress := int(inventory_manager.puzzle_states.get("ngplus_quest_hush_moth", 0))
	if rune_index == sequence[clampi(progress, 0, 2)]:
		progress += 1
		inventory_manager.puzzle_states["ngplus_quest_hush_moth"] = progress
		inventory_manager.save_game()
		message_label.text = "Hush Moth catches the echo. %d / 3" % progress
		if progress >= 3:
			inventory_manager.record_event("ngplus_companion_hush_moth", "Hush Moth completed its unique three-wing echo sequence in the Fivefold Crossing.")
			inventory_manager.mark_ngplus_companion_complete("hush_moth")
			inventory_manager.grant_ngplus_companion_reward("hush_moth")
			message_label.text = "HUSH MOTH'S MEMORY RESTORED — its wing-trail blessing is yours."
	else:
		inventory_manager.puzzle_states["ngplus_quest_hush_moth"] = 0
		inventory_manager.save_game()
		message_label.text = "The wing echoes scatter. Follow right, left, centre."
	ambience_audio.call("play_sfx", "moth_echo")
	queue_redraw()

func _all_ngplus_companion_quests_complete() -> bool:
	for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		if not inventory_manager.has_quest_flag("ngplus_companion_" + companion_id):
			return false
	return true

func _ngplus_boss_sequence() -> Array:
	var difficulty := inventory_manager.difficulty_level()
	var cycle_variant := posmod(maxi(0, inventory_manager.new_game_plus_cycle() - 1), 3)
	var patterns := [
		[[0, 1, 2], [0, 2, 1, 2], [2, 0, 1, 2, 0]],
		[[2, 1, 0], [1, 0, 2, 1], [1, 2, 0, 2, 1]],
		[[1, 2, 0], [2, 1, 0, 1], [0, 2, 1, 0, 2]]
	]
	return patterns[cycle_variant][difficulty]

func _try_unlock_cycle_secret_ending() -> bool:
	if inventory_manager.new_game_plus_cycle() < 3 or inventory_manager.has_quest_flag("ending_cycle_secret"):
		return false
	if not inventory_manager.has_quest_flag("ngplus_boss_complete") or not inventory_manager.has_quest_flag("ngplus_mirror_gate") or not inventory_manager.has_quest_flag("afterglow_trial_final"):
		return false
	if not _all_ngplus_companion_quests_complete():
		return false
	if not inventory_manager.can_begin_new_game_plus() or not _has_all_hidden_memories():
		return false
	for room_id in [11, 12, 13]:
		if not bool(inventory_manager.puzzle_states.get("ngplus_meta_room_" + str(room_id), false)):
			return false
	for companion_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		if not bool(inventory_manager.puzzle_states.get("ngplus_meta_companion_" + companion_id, false)):
			return false
	inventory_manager.record_event("ending_cycle_secret", "Secret ending unlocked: after three New Game+ cycles, every chamber, companion memory and guardian challenge revealed the Sixth Light.")
	finale_emote_kind = "cycle_secret"
	_start_ending_cinematic("cycle_secret")
	return true

func _complete_ngplus_companion_trial(companion_id: String) -> void:
	if inventory_manager.has_quest_flag("ngplus_companion_" + companion_id):
		message_label.text = companion_id.replace("_", " ").capitalize() + " has already restored this memory."
		return
	var progress_key := "ngplus_quest_" + companion_id
	var progress := int(inventory_manager.puzzle_states.get(progress_key, 0))
	var required := 1
	match companion_id:
		"candle_wisp":
			required = 3
		"rootling":
			required = 2
		"stone_listener":
			required = 1
		"veil_watcher":
			required = 1
	if companion_id == "rootling" and inventory_manager.relationship_level(companion_id) < 2:
		message_label.text = "Rootling must trust you before its roots can hold this memory."
		return
	if companion_id == "stone_listener" and not inventory_manager.has_quest_flag("afterglow_trial_echo"):
		message_label.text = "The Listener asks you to complete the three Afterglow lights first."
		return
	if companion_id == "veil_watcher" and not inventory_manager.has_quest_flag("ngplus_companion_candle_wisp"):
		message_label.text = "The Watcher waits until the first companion memory is restored."
		return
	progress += 1
	inventory_manager.puzzle_states[progress_key] = progress
	inventory_manager.save_game()
	if progress >= required:
		inventory_manager.record_event("ngplus_companion_" + companion_id, companion_id.replace("_", " ").capitalize() + " completed a unique New Game+ memory trial.")
		inventory_manager.mark_ngplus_companion_complete(companion_id)
		inventory_manager.grant_ngplus_companion_reward(companion_id)
		message_label.text = companion_id.replace("_", " ").capitalize() + " restored a memory and earned a unique companion blessing."
		ambience_audio.call("play_sfx", "memory_reveal")
	else:
		message_label.text = companion_id.replace("_", " ").capitalize() + " remembers another fragment. %d / %d" % [progress, required]
	queue_redraw()

func _change_room(target_room: int) -> void:
	var previous_room := room_index
	room_index = clampi(target_room, 0, ROOM_NAMES.size() - 1)
	if room_index == 13:
		boss_attack_timer = 5.2
		boss_attack_windup = 0.0
		guardian_intro_time = 3.2
		guardian_attack_pattern_index = 0
	elif room_index == 14:
		guardian_intro_time = 0.0
	elif room_index >= 15 and room_index <= 17:
		arena_boss_timer = 4.0
		arena_boss_pattern_index = 0
		arena_boss_windup = 0.0
		arena_boss_intro = 5.2
		arena_boss_flash = 0.0
		arena_boss_flawless = true
		arena_boss_secret_phase_seen = false
		arena_boss_cinematic_time = 0.0
		arena_boss_cinematic_kind = ""
	inventory_manager.record_event("room_seen_" + str(room_index), "Discovered: " + ROOM_NAMES[room_index] + ".")
	_record_bestiary_room_discovery()
	if room_index >= 11 and room_index <= 13:
		inventory_manager.mark_ngplus_room_found(room_index)
		inventory_manager.record_event("ngplus_room_seen_" + str(room_index), "New Game+ secret chamber discovered: " + ROOM_NAMES[room_index] + ".")
	elif room_index == 14:
		inventory_manager.record_event("sixth_light_sanctum_found", "The Sixth Light Sanctum opened beyond the resolved Guardian.")
	if room_index == 2:
		inventory_manager.record_event("secret_room_found", "The Rootbound Key opened the Veiled Reliquary.")
		player.global_position = Vector2(90, 300)
	elif room_index == 1:
		player.global_position = Vector2(320, 300)
	elif room_index == 3:
		player.global_position = Vector2(320, 300)
	elif room_index == 4:
		player.global_position = Vector2(320, 300)
	elif room_index == 5:
		inventory_manager.record_event("silent_conservatory_found", "The Silent Conservatory was found beyond the hidden reflection.")
		player.global_position = Vector2(110, 300)
	elif room_index == 6:
		inventory_manager.record_event("root_observatory_found", "The Rootbound Observatory was reached through the Fivefold Concordance.")
		player.global_position = Vector2(110, 300)
	elif room_index == 7:
		inventory_manager.record_event("first_dawn_vault_found", "The First Dawn Vault opened behind the Starroot Lens and the five companions' joined light.")
		player.global_position = Vector2(560, 300) if previous_room == 8 else Vector2(110, 300)
	elif room_index == 8:
		inventory_manager.record_event("keeper_wake_found", "The Keeper’s Wake opened after the First Dawn memories answered.")
		player.global_position = Vector2(560, 300) if previous_room == 9 else Vector2(110, 300)
	elif room_index == 9:
		inventory_manager.record_event("unwritten_room_found", "The Unwritten Room opened after the Rootkeeper shared the truth of the five companions.")
		player.global_position = Vector2(560, 300) if previous_room == 10 else Vector2(110, 300)
	elif room_index == 10:
		inventory_manager.record_event("afterglow_room_found", "The Afterglow Chamber opened only after the first ending was written.")
		player.global_position = Vector2(560, 300)
	elif room_index == 11:
		player.global_position = Vector2(110, 300) if previous_room == 10 else Vector2(530, 300)
	elif room_index == 12:
		player.global_position = Vector2(110, 300) if previous_room == 11 else Vector2(530, 300)
	elif room_index == 13:
		player.global_position = Vector2(110, 300) if previous_room == 12 else Vector2(530, 300)
	elif room_index == 14:
		player.global_position = Vector2(530, 300) if previous_room >= 15 else Vector2(110, 300)
	elif room_index >= 15 and room_index <= 17:
		player.global_position = Vector2(110, 300) if previous_room < room_index else Vector2(530, 300)
	elif room_index >= 18 and room_index <= 20:
		player.global_position = Vector2(320, 300)
		secret_boss_timer = 3.2
		secret_boss_windup = 0.0
		secret_boss_pattern_index = 0
		secret_boss_flash = 0.0
		secret_boss_hit_time = 0.0
		secret_boss_death_time = 0.0
		secret_boss_intro_time = 0.0
		var intro_key := "secret_boss_intro_seen_" + str(room_index)
		if not inventory_manager.has_quest_flag("secret_boss_" + str(room_index) + "_complete") and not bool(inventory_manager.puzzle_states.get(intro_key, false)):
			secret_boss_intro_time = 5.2
			secret_boss_intro_elapsed = 0.0
			secret_boss_player_frozen = true
			player.set_physics_process(false)
			inventory_manager.puzzle_states[intro_key] = true
			var intro_cues := ["secret_root_awakening", "secret_glass_awakening", "secret_null_awakening"]
			ambience_audio.call("play_sfx", intro_cues[room_index - 18])
			inventory_manager.record_event("secret_boss_intro_" + str(room_index), "Witnessed the awakening of " + str(_secret_boss_names()[room_index - 18]) + ".")
		inventory_manager.record_event("post_arena_room_" + str(room_index), "Discovered the hidden post-victory chamber: " + ROOM_NAMES[room_index] + ".")
	elif room_index == 21:
		player.global_position = Vector2(320, 312)
		inventory_manager.record_event("unwritten_throne_found", "Beyond the fourth ending, the Unwritten Throne appeared. The First Witness waits among three memory trials.")
	else:
		player.global_position = Vector2(320, 82)
	player.velocity = Vector2.ZERO
	_close_dialogue()
	ambience_audio.call("set_room_theme", room_index)
	ambience_audio.call("set_sixth_light", room_index == 14)
	if room_index == 21:
		ambience_audio.call("play_secret_gallery_theme", 4)
	elif previous_room == 21:
		ambience_audio.call("stop_secret_gallery_theme")
	if room_index == 14 and previous_room != 14:
		ambience_audio.call("play_sfx", "sixth_light")
	ambience_audio.call("play_scene_transition", previous_room, room_index)
	inventory_manager.room_index = room_index
	inventory_manager.save_game()
	queue_redraw()

func _toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible
	if inventory_panel.visible:
		_update_inventory_ui()

func _select_inventory_slot(slot_index: int) -> void:
	inventory_manager.selected_slot = slot_index
	inventory_manager.save_game()
	_update_inventory_ui()

func _equip_selected() -> void:
	if inventory_manager.equip_selected():
		player.equipment_speed_bonus = inventory_manager.movement_bonus()
		message_label.text = "Equipment updated."
	else:
		message_label.text = "This item cannot be equipped."
	_update_inventory_ui()

func _drop_selected() -> void:
	var removed := inventory_manager.drop_selected()
	if not removed.is_empty():
		player.equipment_speed_bonus = inventory_manager.movement_bonus()
		message_label.text = "Dropped: " + inventory_manager.item_name(removed)
		_update_inventory_ui()

func _switch_save_slot(slot_number: int) -> void:
	inventory_manager.switch_slot(slot_number)
	room_index = inventory_manager.room_index
	altar_used = inventory_manager.altar_used
	gallery_progress = int(inventory_manager.puzzle_states.get("echo_gallery", 0))
	archive_progress = int(inventory_manager.puzzle_states.get("rain_archive", 0))
	_close_dialogue()
	ambience_audio.call("set_room_theme", room_index)
	ambience_audio.call("set_sixth_light", room_index == 14)
	ambience_audio.call("set_secret_harmony", inventory_manager.has_quest_flag("root_hollow_fivefold_solved"))
	ambience_audio.call("set_final_harmony", inventory_manager.has_quest_flag("root_observatory_concordance"))
	ambience_audio.call("set_ending_harmony", inventory_manager.has_quest_flag("rootbound_ending_complete"))
	ambience_audio.call("set_ending_variant", "secret" if inventory_manager.has_quest_flag("ending_secret") else ("release" if inventory_manager.has_quest_flag("ending_release") else "dawn"))
	player.global_position = Vector2(320, 82) if room_index == 0 else (Vector2(110, 300) if room_index == 2 or room_index == 5 or room_index == 6 or room_index == 7 or room_index == 8 or room_index == 9 or room_index == 10 or room_index == 11 or room_index == 12 or room_index == 13 or room_index == 14 or room_index == 15 or room_index == 16 or room_index == 17 else Vector2(320, 300))
	player.velocity = Vector2.ZERO
	player.equipment_speed_bonus = inventory_manager.movement_bonus()
	ability_cooldown = 0.0
	ability_effect_time = 0.0
	concordance_pulse_time = 0.0
	concordance_animation_time = 0.0
	finale_emote_time = 0.0
	finale_emote_kind = ""
	finale_cinematic_active = false
	finale_cinematic_time = 0.0
	finale_cinematic_stage = -1
	postgame_panel.visible = false
	postgame_return_after_dialogue = false
	ambience_audio.call("set_ending_scene_phase", 0)
	ability_cycle_index = 0
	_init_creatures()
	_init_hostile_creatures()
	combat_health = combat_max_health
	boss_attack_timer = 3.2
	boss_attack_windup = 0.0
	_update_inventory_ui()
	_update_journal_ui()
	queue_redraw()

func _desktop_inventory_slot_style(selected: bool, hovered: bool) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#30243d") if selected else (Color("#211a2c") if hovered else Color("#181522"))
	style.border_color = Color("#e0bd79") if selected else (Color("#9a7aa8") if hovered else Color("#493a58"))
	style.set_border_width_all(2 if selected else 1)
	style.set_corner_radius_all(0)
	style.content_margin_left = 7.0
	style.content_margin_right = 6.0
	style.content_margin_top = 3.0
	style.content_margin_bottom = 3.0
	style.anti_aliasing = false
	return style


func _update_inventory_ui() -> void:
	if not is_instance_valid(inventory_panel):
		return
	for index in range(inventory_slot_buttons.size()):
		var button := inventory_slot_buttons[index]
		if index < inventory_manager.items.size():
			var item_id: String = inventory_manager.items[index]
			var marker := " *" if inventory_manager.is_equipped(item_id) else ""
			button.text = "%d. %s%s" % [index + 1, inventory_manager.item_name(item_id), marker]
			var icon_atlas := AtlasTexture.new()
			icon_atlas.atlas = INVENTORY_ICON_ATLAS
			icon_atlas.region = Rect2(float(abs(item_id.hash()) % 6) * 32.0, 0.0, 32.0, 32.0)
			button.icon = icon_atlas
			button.expand_icon = true
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_constant_override("h_separation", 9)
			button.disabled = false
		else:
			button.text = "%d. — Empty —" % (index + 1)
			var empty_icon := AtlasTexture.new()
			empty_icon.atlas = INVENTORY_ICON_ATLAS
			empty_icon.region = Rect2(float(index) * 32.0, 0.0, 32.0, 32.0)
			button.icon = empty_icon
			button.expand_icon = true
			button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			button.disabled = true
		var selected := index == inventory_manager.selected_slot and index < inventory_manager.items.size()
		button.add_theme_stylebox_override("normal", _desktop_inventory_slot_style(selected, false) if _is_desktop_build() else _button_style(Color("#493653") if selected else Color("#282033")))
		button.add_theme_stylebox_override("hover", _desktop_inventory_slot_style(selected, true) if _is_desktop_build() else _button_style(Color("#60476a")))
	var selected_id := inventory_manager.selected_item_id()
	if selected_id.is_empty():
		inventory_description.text = "Select an item to read its description."
	else:
		inventory_description.text = inventory_manager.item_description(selected_id)
	if is_instance_valid(equip_button):
		var can_equip := false
		if not selected_id.is_empty() and InventoryScript.ITEMS.has(selected_id):
			var selected_data: Dictionary = InventoryScript.ITEMS[selected_id]
			can_equip = str(selected_data.get("kind", "quest")) != "quest"
		equip_button.disabled = not can_equip
	if is_instance_valid(drop_button):
		drop_button.disabled = selected_id.is_empty()
	for i in range(save_slot_buttons.size()):
		save_slot_buttons[i].text = ("▶ " if inventory_manager.save_slot == i + 1 else "") + "SAVE %d" % (i + 1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(inventory_manager):
		inventory_manager.room_index = room_index
		inventory_manager.altar_used = altar_used
		inventory_manager.save_game()

func _draw_room_interactives() -> void:
	# All sprites are centred on the existing interaction coordinates.
	# This function is presentation-only: it does not create collision or mutate puzzle state.
	match room_index:
		0:
			_draw_interactive_sprite(3, Vector2(320, 220), Vector2(56, 48), not altar_used, 0.1)
		1:
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 52), inventory_manager.secret_unlocked, 0.3)
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.8)
		2:
			_draw_interactive_sprite(5, Vector2(320, 65), Vector2(44, 52), true, 0.4)
		3:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("gallery_puzzle_solved"), 0.6)
		4:
			_draw_interactive_sprite(5, Vector2(320, 65), Vector2(44, 50), true, 0.3)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("archive_puzzle_solved") and inventory_manager.has_quest_flag("secret_path_revealed"), 0.8)
		5:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.1)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("root_hollow_fivefold_solved"), 0.7)
			if not inventory_manager.has_quest_flag("silent_bloom_found"):
				_draw_interactive_sprite(4, Vector2(320, 180), Vector2(34, 40), true, 1.1)
			_draw_interactive_sprite(4, Vector2(580, 140), Vector2(34, 40), true, 0.5)
			if inventory_manager.has_quest_flag("conservatory_secret_open"):
				_draw_interactive_sprite(1, Vector2(485, 260), Vector2(28, 32), true, 0.4)
				_draw_interactive_sprite(1, Vector2(555, 260), Vector2(28, 32), true, 0.9)
			if inventory_manager.has_quest_flag("root_hollow_chorus_solved"):
				for leaf_point in [Vector2(480, 120), Vector2(520, 120), Vector2(560, 120)]:
					_draw_interactive_sprite(0, leaf_point, Vector2(22, 30), true, leaf_point.x * 0.01)
			if inventory_manager.has_quest_flag("root_hollow_memory_solved"):
				for memory_sigil in [Vector2(480, 175), Vector2(520, 175), Vector2(560, 175)]:
					_draw_interactive_sprite(0, memory_sigil, Vector2(22, 30), true, memory_sigil.x * 0.01)
		6:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("root_observatory_concordance"), 0.6)
			if inventory_manager.has_item("starroot_lens"):
				_draw_interactive_sprite(3, Vector2(320, 280), Vector2(46, 42), inventory_manager.has_quest_flag("root_observatory_resonance"), 0.9)
		7:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("rootbound_final_chord"), 0.6)
		8:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("rootkeeper_words"), 0.6)
			_draw_interactive_sprite(3, Vector2(320, 126), Vector2(54, 60), inventory_manager.has_quest_flag("rootkeeper_trial_solved"), 1.0)
		9:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), _has_named_ending(), 0.6)
			_draw_interactive_sprite(3, Vector2(320, 220), Vector2(52, 48), true, 1.0)
		10:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), bool(inventory_manager.puzzle_states.get("ngplus_active", false)), 0.6)
			for trial_point in [Vector2(180, 145), Vector2(320, 145), Vector2(460, 145)]:
				_draw_interactive_sprite(0, trial_point, Vector2(28, 34), inventory_manager.has_quest_flag("afterglow_trial_echo"), trial_point.x * 0.01)
			_draw_interactive_sprite(3, Vector2(320, 250), Vector2(44, 36), inventory_manager.has_quest_flag("afterglow_trial_bonds"), 1.0)
			_draw_interactive_sprite(4, Vector2(320, 190), Vector2(28, 36), true, 1.2)
		11:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), _all_ngplus_companion_quests_complete(), 0.6)
			for trial_point in [Vector2(120, 180), Vector2(190, 180), Vector2(220, 180), Vector2(250, 180), Vector2(320, 180), Vector2(420, 180), Vector2(520, 180)]:
				_draw_interactive_sprite(1, trial_point, Vector2(24, 30), true, trial_point.x * 0.01)
		12:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			_draw_interactive_sprite(5, Vector2(580, 300), Vector2(44, 50), inventory_manager.has_quest_flag("ngplus_mirror_gate"), 0.6)
		13:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			for boss_point in [Vector2(200, 220), Vector2(320, 220), Vector2(440, 220)]:
				_draw_interactive_sprite(0, boss_point, Vector2(28, 34), inventory_manager.has_quest_flag("ngplus_boss_complete"), boss_point.x * 0.01)
		14:
			_draw_interactive_sprite(5, Vector2(60, 300), Vector2(40, 48), true, 0.2)
			if inventory_manager.has_quest_flag("sixth_light_scene_seen"):
				_draw_interactive_sprite(5, Vector2(592, 300), Vector2(48, 54), true, 0.6)
			_draw_interactive_sprite(4, Vector2(320, 170), Vector2(34, 40), inventory_manager.has_quest_flag("sixth_light_scene_seen"), 1.0)
		15, 16, 17:
			if inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
				_draw_interactive_sprite(5, Vector2(320, 90), Vector2(48, 58), true, float(room_index) * 0.2)
		18, 19, 20:
			for rune_point in _post_arena_rune_points(room_index):
				_draw_interactive_sprite(0, rune_point, Vector2(28, 34), inventory_manager.has_quest_flag("post_arena_trial_" + str(room_index)), rune_point.x * 0.01)
			_draw_interactive_sprite(3, Vector2(320, 245), Vector2(48, 46), inventory_manager.has_quest_flag("post_arena_trial_" + str(room_index)), 0.8)
			_draw_interactive_sprite(5, Vector2(320, 300), Vector2(42, 48), true, 1.2)
		21:
			pass

func _draw() -> void:
	_draw_floor()
	_draw_material_detail_pass()
	_draw_back_wall()
	_draw_archway()
	_draw_pillars_and_roots()
	_draw_props()
	_draw_room_details()
	_draw_environmental_motion()
	if room_index == 2:
		_draw_secret_room()
	_draw_runes()
	if room_index == 5:
		_draw_silent_conservatory()
	elif room_index == 6:
		_draw_root_observatory()
		_draw_observatory_companion_echoes()
	elif room_index == 7:
		_draw_first_dawn_vault()
	elif room_index == 8:
		_draw_keeper_wake()
	elif room_index == 9:
		_draw_unwritten_room()
	elif room_index == 10:
		_draw_afterglow_chamber()
	elif room_index == 11:
		_draw_fivefold_crossing()
	elif room_index == 12:
		_draw_mirror_orchard()
	elif room_index == 13:
		_draw_afterglow_boss()
	elif room_index == 14:
		_draw_sixth_light_sanctum()
	elif room_index >= 15 and room_index <= 17:
		_draw_arena_boss()
		if inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
			var portal_pulse := 0.5 + 0.5 * sin(ambient_clock * 2.0)
			draw_arc(Vector2(320, 90), 18.0 + portal_pulse * 4.0, 0.0, TAU, 24, Color("#c4d6a0", 0.8), 2.0)
			draw_circle(Vector2(320, 90), 6.0 + portal_pulse * 2.0, Color("#d7edb5", 0.35))
	elif room_index >= 18 and room_index <= 20:
		_draw_post_arena_chamber()
		_draw_secret_arena_boss()
		if room_index == 20 and inventory_manager.has_quest_flag("secret_ending_fourth_complete"):
			var portal_pulse := 0.5 + 0.5 * sin(ambient_clock * 1.4)
			draw_arc(Vector2(320, 86), 23.0 + portal_pulse * 5.0, 0.0, TAU, 36, Color("#d9c5ed", 0.9), 3.0)
			draw_arc(Vector2(320, 86), 15.0 + portal_pulse * 3.0, 0.0, TAU, 28, Color("#a9d8e6", 0.75), 2.0)
			draw_circle(Vector2(320, 86), 7.0 + portal_pulse * 2.0, Color("#e8d9f4", 0.24))
	elif room_index == 21:
		_draw_unwritten_throne()
	if room_index == 8 or room_index == 9 or (room_index >= 11 and room_index <= 14):
		_draw_finale_companions()
	if finale_emote_time > 0.0:
		_draw_finale_mage_emote()
	_draw_pickups()
	_draw_chests()
	_draw_creatures()
	_draw_hostile_creatures()
	_draw_rare_reward_cinematic()
	_draw_guardian_intro()
	_draw_guardian_ascension_cinematic()
	_draw_guardian_attack()
	_draw_arena_boss_attack()
	_draw_companion_target_effect()
	_draw_basic_attack_arc()
	_draw_heavy_attack_arc()
	_draw_dodge_afterimage()
	if companion_combo_time > 0.0:
		_draw_companion_concordance_effect()
	if bool(inventory_manager.puzzle_states.get("ngplus_crown_unlocked", false)):
		_draw_ngplus_crown_reward()
	if inventory_manager.new_game_plus_cycle() > 0:
		_draw_companion_rewards()
	_draw_ambient()
	_draw_puzzles()
	_draw_hidden_memories()
	_draw_room_interactives()
	if finale_cinematic_active:
		_draw_ending_cinematic()
	if room_index == 1:
		_draw_second_room()
	if ending_gallery_replay_time > 0.0:
		_draw_secret_ending_replay()


func _equipped_ability_ids() -> Array[String]:
	var result: Array[String] = []
	for kind in ["charm", "focus", "cloak"]:
		var item_id := str(inventory_manager.equipped.get(kind, ""))
		if not item_id.is_empty():
			result.append(item_id)
	return result

func _equipped_ability_kind() -> String:
	var ids := _equipped_ability_ids()
	if ids.is_empty():
		ability_cycle_index = 0
		return ""
	ability_cycle_index = posmod(ability_cycle_index, ids.size())
	return ids[ability_cycle_index]

func _cycle_equipped_ability() -> void:
	var ids := _equipped_ability_ids()
	if ids.size() <= 1:
		message_label.text = "Equip another relic to switch active abilities."
		return
	ability_cycle_index = (ability_cycle_index + 1) % ids.size()
	message_label.text = "ACTIVE RELIC: " + inventory_manager.item_name(_equipped_ability_kind())
	_update_journal_ui()

func _activate_ability() -> void:
	if ability_cooldown > 0.0:
		return
	var relic_id := _equipped_ability_kind()
	if relic_id.is_empty():
		message_label.text = "Equip a relic to awaken its ability."
		return
	ability_cooldown = 7.0
	if is_instance_valid(player) and player.has_method("play_cast"):
		player.call("play_cast")
	match relic_id:
		"ember_locket":
			ability_effect_time = 2.8
			message_label.text = "EMBER HEART — a brief warm surge carries you onward."
			inventory_manager.record_event("ability_ember", "Ember Locket awakened: Ember Heart grants a short burst of speed.")
		"ash_coin":
			treasure_reveal_time = 4.0
			message_label.text = "COINSONG — hidden treasure marks glimmer."
			inventory_manager.record_event("ability_coin", "Ashen Coin awakened: Coinsong reveals nearby treasure marks.")
		"old_charm":
			rune_reveal_time = 3.5
			message_label.text = "QUIET WARD — forgotten runes shimmer."
			inventory_manager.record_event("ability_ward", "Old Charm awakened: Quiet Ward reveals faint rune marks.")
		"sealed_relic":
			rune_reveal_time = 4.5
			message_label.text = "SEAL UNBOUND — ancient inscriptions answer."
			inventory_manager.record_event("ability_seal", "Sealed Relic awakened: Seal Unbound traces hidden inscriptions.")
		"moon_shard":
			creature_reveal_time = 4.5
			message_label.text = "MOON ECHO — unseen presences become visible."
			inventory_manager.record_event("ability_moon", "Moon Shard awakened: Moon Echo outlines wandering presences.")
		"dusk_focus":
			creature_reveal_time = 6.0
			message_label.text = "DUSK MAP — the room's quiet inhabitants are outlined."
			inventory_manager.record_event("ability_dusk", "Dusk Focus awakened: Dusk Map reveals the creatures' paths.")
		"rootweave_cloak":
			ability_effect_time = 2.2
			message_label.text = "MOTHSTEP — slip swiftly between the old stones."
			inventory_manager.record_event("ability_mothstep", "Rootweave Mantle awakened: Mothstep grants a brief swift passage.")
	_trigger_companion_concordance(relic_id)
	_perform_combat_cast(relic_id, aim_direction)
	_execute_companion_target_action(aim_direction)
	_update_journal_ui()
	queue_redraw()

func _trigger_companion_concordance(relic_id: String) -> void:
	var bonded_ids: Array[String] = []
	for creature in creatures:
		var creature_id := str(creature.id)
		if inventory_manager.relationship_level(creature_id) >= 2 or inventory_manager.has_quest_flag("bond_" + creature_id):
			bonded_ids.append(creature_id)
	companion_combo_count = bonded_ids.size()
	if companion_combo_count < 2:
		return
	companion_combo_participants = bonded_ids.duplicate()
	companion_combo_elapsed = 0.0
	companion_combo_stage = "chain"
	companion_combo_stage_index = 0
	companion_combo_relic = relic_id
	companion_combo_time = 3.2 if companion_combo_count < 5 else 5.0
	concordance_pulse_time = maxf(concordance_pulse_time, companion_combo_time)
	concordance_animation_time = 0.0
	creature_reveal_time = maxf(creature_reveal_time, 2.8)
	if companion_combo_count >= 5:
		companion_combo_kind = "fivefold_chorus"
		message_label.text = "FIVEFOLD CHORUS — all five bonds answer the relic."
		inventory_manager.record_event("companion_combo_fivefold", "All five companions joined their light in a Fivefold Chorus.")
	elif companion_combo_count >= 3:
		companion_combo_kind = "rootstone_resonance"
		message_label.text = "ROOTSTONE RESONANCE — three companion bonds strengthen the relic."
		inventory_manager.record_event("companion_combo_triple", "Three companions combined their resonance with a relic ability.")
	else:
		companion_combo_kind = "ember_moon_echo"
		message_label.text = "EMBER-MOON ECHO — two companion bonds echo the relic."
		inventory_manager.record_event("companion_combo_pair", "Two companions combined their resonance with a relic ability.")

func _get_bonded_companion_ids() -> Array[String]:
	var result: Array[String] = []
	for creature in creatures:
		var creature_id := str(creature.id)
		if inventory_manager.relationship_level(creature_id) >= 2 or inventory_manager.has_quest_flag("bond_" + creature_id):
			result.append(creature_id)
	return result

func _is_inside_aim_arc(target_position: Vector2, direction: Vector2) -> bool:
	if direction.length_squared() <= 0.01:
		return true
	var offset := target_position - player.global_position
	if offset.length_squared() <= 0.01:
		return true
	return direction.normalized().dot(offset.normalized()) >= 0.35

func _execute_companion_target_action(direction: Vector2 = Vector2.ZERO) -> void:
	var bonded_ids := _get_bonded_companion_ids()
	if bonded_ids.is_empty():
		return
	var companion_id := bonded_ids[posmod(companion_combat_index, bonded_ids.size())]
	companion_combat_index = (companion_combat_index + 1) % bonded_ids.size()
	if room_index == 13 and not inventory_manager.has_quest_flag("ngplus_boss_complete"):
		var boss_points: Array[Vector2] = [Vector2(200, 220), Vector2(320, 220), Vector2(440, 220)]
		var target_index := -1
		var target_distance := 100000.0
		for index in range(boss_points.size()):
			if not _is_inside_aim_arc(boss_points[index], direction):
				continue
			var distance := player.global_position.distance_to(boss_points[index])
			if distance < target_distance:
				target_distance = distance
				target_index = index
		if target_index >= 0 and target_distance <= 150.0:
			_apply_companion_guardian_strike(companion_id, target_index, boss_points[target_index])
			return
	var hostile_index := -1
	var hostile_distance := 190.0
	for index in range(hostile_creatures.size()):
		var enemy: Dictionary = hostile_creatures[index]
		if not bool(enemy.alive) or int(enemy.room) != room_index:
			continue
		if not _is_inside_aim_arc(enemy.position, direction):
			continue
		var distance := player.global_position.distance_to(enemy.position)
		if distance < hostile_distance:
			hostile_distance = distance
			hostile_index = index
	if hostile_index >= 0:
		var target: Dictionary = hostile_creatures[hostile_index]
		var damage := 1
		match companion_id:
			"candle_wisp":
				damage = 2
				ability_effect_time = maxf(ability_effect_time, 0.9)
			"hush_moth":
				target.windup = 0.0
				target.cooldown = maxf(float(target.cooldown), 1.0)
				creature_reveal_time = maxf(creature_reveal_time, 1.8)
			"rootling":
				if is_instance_valid(player):
					player.ability_speed_bonus = maxf(player.ability_speed_bonus, 0.35)
			"stone_listener":
				concordance_pulse_time = maxf(concordance_pulse_time, 1.0)
			"veil_watcher":
				target.windup = 0.0
		target.hp = maxi(0, int(target.hp) - damage)
		companion_combat_effect_kind = companion_id
		companion_combat_target_type = "enemy"
		companion_combat_target_position = target.position
		companion_combat_effect_time = 1.1
		companion_attack_anim = 0.62
		if int(target.hp) <= 0:
			_begin_hostile_death(target)
			_grant_combat_reward(target)
			message_label.text = companion_id.replace("_", " ").to_upper() + " defeats " + str(target.name) + "."
		else:
			message_label.text = companion_id.replace("_", " ").to_upper() + " strikes " + str(target.name) + "."
		hostile_creatures[hostile_index] = target
		inventory_manager.save_game()
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "fivefold")
		queue_redraw()
		return
	var nearest: Dictionary = {}
	var nearest_distance := 180.0
	for creature in creatures:
		var creature_id := str(creature.id)
		if int(creature.room) != room_index or not bonded_ids.has(creature_id):
			continue
		if not _is_inside_aim_arc(creature.position, direction):
			continue
		var distance := player.global_position.distance_to(creature.position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest = creature
	if not nearest.is_empty():
		var ally_id := str(nearest.id)
		companion_combat_effect_kind = ally_id
		companion_combat_target_type = "ally"
		companion_combat_target_position = nearest.position
		companion_combat_effect_time = 1.25
		match ally_id:
			"candle_wisp":
				ability_effect_time = maxf(ability_effect_time, 1.4)
				message_label.text = "CANDLE WISP — ember guard surrounds you."
			"hush_moth":
				creature_reveal_time = maxf(creature_reveal_time, 2.2)
				message_label.text = "HUSH MOTH — its wingbeat reveals nearby presences."
			"rootling":
				if is_instance_valid(player):
					player.ability_speed_bonus = maxf(player.ability_speed_bonus, 0.35)
				ability_effect_time = maxf(ability_effect_time, 1.1)
				message_label.text = "ROOTLING — living roots steady your steps."
			"stone_listener":
				concordance_pulse_time = maxf(concordance_pulse_time, 1.5)
				message_label.text = "STONE LISTENER — a protective resonance answers."
			"veil_watcher":
				creature_reveal_time = maxf(creature_reveal_time, 2.8)
				message_label.text = "VEIL WATCHER — afterimages expose hidden paths."
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "fivefold")
		queue_redraw()

func _apply_companion_guardian_strike(companion_id: String, boss_index: int, target_position: Vector2) -> void:
	companion_attack_anim = 0.62
	companion_combat_effect_kind = companion_id
	companion_combat_target_type = "guardian"
	companion_combat_target_position = target_position
	companion_combat_effect_time = 1.0
	var sequence: Array = _ngplus_boss_sequence()
	var progress := int(inventory_manager.puzzle_states.get("ngplus_boss_sequence", 0))
	var expected_index := int(sequence[clampi(progress, 0, sequence.size() - 1)])
	if boss_index == expected_index:
		progress += 1
		boss_phase = 1 + int(floor(float(progress) * 3.0 / float(maxi(1, sequence.size()))))
		inventory_manager.puzzle_states["ngplus_boss_sequence"] = progress
		message_label.text = str(companion_id.replace("_", " ").to_upper()) + " STRIKES THE GUARDIAN'S MEMORY. %d / %d" % [progress, sequence.size()]
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "fivefold")
		if progress >= sequence.size():
			boss_attack_windup = 0.0
			boss_attack_timer = 999.0
			inventory_manager.record_event("ngplus_boss_complete", "The Afterglow guardian was resolved through companion combat abilities and the five companions shared memory.")
			_sync_bestiary_trophies()
			_unlock_bestiary_origin("afterglow_guardian")
			if journal_panel.visible and journal_page == "bestiary":
				_update_journal_ui()
			inventory_manager.record_event("ngplus_reward_cycle_" + str(inventory_manager.new_game_plus_cycle()), "New Game+ cycle reward: the Afterglow Crown was earned.")
			inventory_manager.puzzle_states["ngplus_crown_unlocked"] = true
			inventory_manager.puzzle_states["ngplus_reward_shards"] = int(inventory_manager.puzzle_states.get("ngplus_reward_shards", 0)) + 1
			inventory_manager.puzzle_states["combat_shards"] = int(inventory_manager.puzzle_states.get("combat_shards", 0)) + 12
			message_label.text = "THE AFTERGLOW CROWN IS YOURS — the guardian's final ward breaks."
			_try_unlock_cycle_secret_ending()
	else:
		inventory_manager.puzzle_states["ngplus_boss_sequence"] = 0
		message_label.text = "The guardian deflects the strike. Its rune sequence begins again."
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "mirror")
	inventory_manager.save_game()
	queue_redraw()

func _draw_basic_attack_arc() -> void:
	if basic_attack_flash <= 0.0 or not is_instance_valid(player):
		return
	var direction: Vector2 = aim_direction.normalized() if aim_direction.length_squared() > 0.01 else player.facing.normalized()
	if direction.length_squared() <= 0.01:
		direction = Vector2.DOWN
	var center: Vector2 = player.global_position + direction * 19.0
	var strength := clampf(basic_attack_flash / 0.22, 0.0, 1.0)
	var angle: float = direction.angle()
	draw_arc(center, 25.0, angle - 0.92, angle + 0.92, 14, Color("#f4d5e8", strength), 3.0)
	for pixel_index in range(3):
		var pixel_angle: float = angle - 0.55 + float(pixel_index) * 0.55
		var point: Vector2 = center + Vector2(cos(pixel_angle), sin(pixel_angle)) * 27.0
		draw_rect(Rect2(point.round(), Vector2(3, 2)), Color("#ffe4c2", strength))


func _draw_heavy_attack_arc() -> void:
	if heavy_attack_flash <= 0.0 or not is_instance_valid(player):
		return
	var direction: Vector2 = aim_direction.normalized() if aim_direction.length_squared() > 0.01 else player.facing.normalized()
	if direction.length_squared() <= 0.01:
		direction = Vector2.DOWN
	var center: Vector2 = player.global_position + direction * 24.0
	var strength: float = clampf(heavy_attack_flash / 0.34, 0.0, 1.0)
	var angle: float = direction.angle()
	draw_arc(center, 37.0, angle - 1.15, angle + 1.15, 18, Color("#f5d49a", strength), 4.0)
	draw_arc(center, 30.0, angle - 0.88, angle + 0.88, 14, Color("#fff0cf", strength * 0.8), 2.0)

func _draw_dodge_afterimage() -> void:
	if dodge_time <= 0.0 or not is_instance_valid(player):
		return
	var strength: float = clampf(dodge_time / 0.24, 0.0, 1.0)
	var origin: Vector2 = player.global_position - dodge_direction * (12.0 + (1.0 - strength) * 22.0)
	draw_rect(Rect2(origin - Vector2(9, 15), Vector2(18, 30)), Color("#a9d8e6", strength * 0.30), true)
	draw_rect(Rect2(origin - Vector2(5, 11), Vector2(10, 22)), Color("#e0d6f0", strength * 0.22), true)

func _draw_companion_target_effect() -> void:
	if companion_combat_effect_time <= 0.0:
		return
	var strength := clampf(companion_combat_effect_time / 1.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(ambient_clock * 17.0)
	var center := companion_combat_target_position
	var tint := Color("#f0bd79")
	match companion_combat_effect_kind:
		"candle_wisp":
			tint = Color("#ffc477")
		"hush_moth":
			tint = Color("#d9c4ff")
		"rootling":
			tint = Color("#a6c985")
		"stone_listener":
			tint = Color("#a8d7e8")
		"veil_watcher":
			tint = Color("#c8b3e8")
	var radius := 13.0 + pulse * (18.0 if companion_combat_target_type == "guardian" else 7.0)
	if companion_attack_anim > 0.0:
		var slash := 1.0 - companion_attack_anim / 0.62
		draw_arc(center, 20.0 + slash * 24.0, -1.2 + slash, 1.2 + slash, 24, Color(tint.r, tint.g, tint.b, 0.92), 4.0)
	draw_arc(center, radius, ambient_clock * 2.0, ambient_clock * 2.0 + TAU * 0.82, 28, Color(tint.r, tint.g, tint.b, 0.9 * strength), 3.0)
	for shard in range(5):
		var angle := ambient_clock * 2.8 + float(shard) * TAU / 5.0
		var point := center + Vector2(cos(angle), sin(angle)) * (radius + 5.0)
		draw_rect(Rect2(point, Vector2(3, 3)), Color(tint.r, tint.g, tint.b, strength))
	var attack_phase := ambient_clock * 12.0
	match companion_combat_effect_kind:
		"candle_wisp":
			draw_circle(center + Vector2(0, -8), 8.0 + pulse * 7.0, Color(1.0, 0.48, 0.18, 0.16 * strength))
			for spark in range(6):
				var a := attack_phase + float(spark) * TAU / 6.0
				draw_rect(Rect2(center + Vector2(cos(a), sin(a)) * (radius + 8.0), Vector2(3, 3)), Color("#ffe0a0"))
		"hush_moth":
			var wing := 13.0 + pulse * 12.0
			draw_line(center, center + Vector2(-wing, -wing * 0.55), tint, 3.0)
			draw_line(center, center + Vector2(wing, -wing * 0.55), tint, 3.0)
		"rootling":
			for root_index in range(5):
				var root_angle := -PI * 0.9 + float(root_index) * PI * 0.45
				var tip := center + Vector2(cos(root_angle), sin(root_angle)) * (radius + 13.0 + pulse * 5.0)
				draw_line(center, tip, tint, 2.0)
		"stone_listener":
			for ring_index in range(3):
				draw_arc(center, radius + ring_index * 8.0 + pulse * 4.0, attack_phase * 0.1, attack_phase * 0.1 + TAU * 0.8, 24, Color(tint.r, tint.g, tint.b, 0.55 * strength), 2.0)
		"veil_watcher":
			draw_arc(center + Vector2(-7, 0), radius * 0.75, -1.0, 2.2, 20, Color(tint.r, tint.g, tint.b, 0.55 * strength), 2.0)
			draw_arc(center + Vector2(7, 0), radius * 0.75, 2.0, 5.2, 20, Color(tint.r, tint.g, tint.b, 0.55 * strength), 2.0)
	if companion_combat_target_type == "guardian":
		draw_line(center + Vector2(-18, -18), center + Vector2(18, 18), Color(tint.r, tint.g, tint.b, 0.75 * strength), 2.0)
		draw_line(center + Vector2(18, -18), center + Vector2(-18, 18), Color(tint.r, tint.g, tint.b, 0.75 * strength), 2.0)

func _perform_basic_attack() -> void:
	if basic_attack_cooldown > 0.0 or not is_instance_valid(player):
		return
	if (is_instance_valid(startup_layer) and startup_layer.visible) or (is_instance_valid(settings_root) and settings_root.visible):
		return
	basic_attack_cooldown = 0.42
	basic_attack_flash = 0.22
	melee_combo_count = mini(melee_combo_count + 1, 3)
	melee_combo_timer = 0.85
	if player.has_method("play_cast"):
		player.call("play_cast")
	if room_index >= 15 and room_index <= 17:
		_damage_arena_boss("basic_strike")
		return
	if room_index >= 18 and room_index <= 20:
		_damage_secret_arena_boss("basic_strike")
		return
	var direction: Vector2 = aim_direction.normalized() if aim_direction.length_squared() > 0.01 else player.facing.normalized()
	if direction.length_squared() <= 0.01:
		direction = Vector2.DOWN
	var target_index := -1
	var target_distance := 76.0
	for index in range(hostile_creatures.size()):
		var enemy: Dictionary = hostile_creatures[index]
		if not bool(enemy.get("alive", false)) or int(enemy.get("room", -1)) != room_index:
			continue
		var offset: Vector2 = enemy.position - player.global_position
		var distance := offset.length()
		if distance > target_distance or (distance > 0.01 and direction.dot(offset.normalized()) < 0.35):
			continue
		if distance < target_distance:
			target_distance = distance
			target_index = index
	if target_index < 0:
		message_label.text = "ARCANE STRIKE · no enemy in reach."
		queue_redraw()
		return
	var enemy: Dictionary = hostile_creatures[target_index]
	var strike_damage: int = 2 if melee_combo_count >= 3 else 1
	enemy.hp = maxi(0, int(enemy.hp) - strike_damage)
	enemy.hit_flash = 0.20
	enemy.hit_direction = direction
	enemy.windup = 0.0
	enemy.recovery = maxf(float(enemy.get("recovery", 0.0)), 0.38)
	enemy.cooldown = maxf(float(enemy.get("cooldown", 0.0)), 0.65)
	companion_combat_effect_kind = "veil_watcher"
	companion_combat_target_type = "enemy"
	companion_combat_target_position = enemy.position
	companion_combat_effect_time = 0.48
	companion_attack_anim = 0.42
	if int(enemy.hp) <= 0:
		_begin_hostile_death(enemy)
		_grant_combat_reward(enemy)
		message_label.text = "ARCANE STRIKE · " + str(enemy.name) + " defeated."
	else:
		message_label.text = "ARCANE STRIKE · %s · %d / %d" % [str(enemy.name), int(enemy.hp), int(enemy.max_hp)]
	hostile_creatures[target_index] = enemy
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_sfx", "boss_strike")
	inventory_manager.save_game()
	queue_redraw()


func _perform_heavy_attack() -> void:
	if heavy_attack_cooldown > 0.0 or not is_instance_valid(player):
		return
	if (is_instance_valid(startup_layer) and startup_layer.visible) or (is_instance_valid(settings_root) and settings_root.visible):
		return
	heavy_attack_cooldown = 1.15
	heavy_attack_flash = 0.34
	melee_combo_count = 0
	melee_combo_timer = 0.0
	var direction: Vector2 = aim_direction.normalized() if aim_direction.length_squared() > 0.01 else player.facing.normalized()
	if direction.length_squared() <= 0.01:
		direction = Vector2.DOWN
	if room_index >= 15 and room_index <= 17:
		_damage_arena_boss("sealed_relic")
		return
	if room_index >= 18 and room_index <= 20:
		_damage_secret_arena_boss("sealed_relic")
		return
	var best_index := -1
	var best_distance := 104.0
	for index in range(hostile_creatures.size()):
		var candidate: Dictionary = hostile_creatures[index]
		if not bool(candidate.get("alive", false)) or int(candidate.get("room", -1)) != room_index:
			continue
		var offset: Vector2 = candidate.position - player.global_position
		var distance: float = offset.length()
		if distance <= best_distance and (distance <= 0.01 or direction.dot(offset.normalized()) >= 0.05):
			best_distance = distance
			best_index = index
	if best_index < 0:
		message_label.text = "HEAVY STRIKE · no enemy in reach."
		queue_redraw()
		return
	var target: Dictionary = hostile_creatures[best_index]
	target.hp = maxi(0, int(target.hp) - 2)
	target.hit_flash = 0.34
	target.hit_direction = direction
	target.windup = 0.0
	target.recovery = maxf(float(target.get("recovery", 0.0)), 0.58)
	if int(target.hp) <= 0:
		_begin_hostile_death(target)
		_grant_combat_reward(target)
		message_label.text = "HEAVY STRIKE · " + str(target.name) + " defeated."
	else:
		message_label.text = "HEAVY STRIKE · %s · %d / %d" % [str(target.name), int(target.hp), int(target.max_hp)]
	hostile_creatures[best_index] = target
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_sfx", "boss_strike")
	inventory_manager.save_game()
	queue_redraw()

func _perform_dodge() -> void:
	if dodge_cooldown > 0.0 or dodge_time > 0.0 or not is_instance_valid(player):
		return
	if (is_instance_valid(startup_layer) and startup_layer.visible) or (is_instance_valid(settings_root) and settings_root.visible):
		return
	var move_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_direction.length_squared() <= 0.01:
		move_direction = aim_direction.normalized() if aim_direction.length_squared() > 0.01 else player.facing.normalized()
	if move_direction.length_squared() <= 0.01:
		move_direction = Vector2.DOWN
	dodge_direction = move_direction.normalized()
	dodge_time = 0.24
	dodge_cooldown = 0.85
	combat_invulnerability = maxf(combat_invulnerability, 0.30)
	player.velocity = dodge_direction * 360.0
	player.move_and_slide()
	message_label.text = "DODGE · brief invulnerability"
	queue_redraw()

func _perform_combat_cast(relic_id: String, direction: Vector2 = Vector2.ZERO) -> void:
	if room_index >= 15 and room_index <= 17:
		_damage_arena_boss(relic_id)
		return
	if room_index >= 18 and room_index <= 20:
		_damage_secret_arena_boss(relic_id)
		return
	if room_index == 13 and not inventory_manager.has_quest_flag("ngplus_boss_complete"):
		return
	var best_index := -1
	var best_distance := 190.0
	for index in range(hostile_creatures.size()):
		var enemy: Dictionary = hostile_creatures[index]
		if not bool(enemy.alive) or int(enemy.room) != room_index:
			continue
		if not _is_inside_aim_arc(enemy.position, direction):
			continue
		var distance := player.global_position.distance_to(enemy.position)
		if distance < best_distance:
			best_distance = distance
			best_index = index
	if best_index < 0:
		return
	var enemy: Dictionary = hostile_creatures[best_index]
	var damage := 2 if relic_id in ["ember_locket", "sealed_relic"] else 1
	enemy.hp = maxi(0, int(enemy.hp) - damage)
	companion_combat_effect_kind = "candle_wisp" if relic_id == "ember_locket" else "veil_watcher"
	companion_combat_target_type = "enemy"
	companion_combat_target_position = enemy.position
	companion_combat_effect_time = 0.85
	companion_attack_anim = 0.5
	if int(enemy.hp) <= 0:
		_begin_hostile_death(enemy)
		_grant_combat_reward(enemy)
		message_label.text = str(enemy.name) + " fades into quiet motes. " + message_label.text
	else:
		message_label.text = str(enemy.name) + " staggered. %d / %d vitality remains." % [enemy.hp, enemy.max_hp]
	hostile_creatures[best_index] = enemy
	inventory_manager.save_game()
	queue_redraw()
func _refresh_secret_endings_unlocks() -> void:
	var ending_flags := ["secret_ending_crownroot", "secret_ending_glass_choir", "secret_ending_nullstar"]
	var all_three_complete := true
	for ending_flag in ending_flags:
		if not inventory_manager.has_quest_flag(ending_flag):
			all_three_complete = false
			break
	if not all_three_complete:
		return
	if not inventory_manager.has_quest_flag("secret_ending_fourth_unlocked"):
		inventory_manager.record_event("secret_ending_fourth_unlocked", "The three secret endings answered together. A fourth page has appeared beyond their final notes.")
	if not bool(inventory_manager.puzzle_states.get("secret_gallery_rewards_issued", false)):
		inventory_manager.puzzle_states["secret_gallery_rewards_issued"] = true
		_grant_secret_gallery_reward("triune_coda", "secret_gallery_reward_triune_coda")
		_grant_secret_gallery_reward("threefold_seal", "secret_gallery_reward_threefold_seal")
		inventory_manager.save_game()

func _grant_secret_gallery_reward(item_id: String, reward_flag: String) -> void:
	if inventory_manager.has_quest_flag(reward_flag):
		return
	if inventory_manager.has_item(item_id):
		inventory_manager.record_event(reward_flag, "Secret ending gallery keepsake recorded: " + inventory_manager.item_name(item_id) + ".")
	elif inventory_manager.add_item(item_id):
		inventory_manager.record_event(reward_flag, "Exclusive gallery keepsake recovered: " + inventory_manager.item_name(item_id) + ".")
		if is_instance_valid(player):
			player.equipment_speed_bonus = inventory_manager.movement_bonus()
	else:
		inventory_manager.puzzle_states["secret_gallery_reward_pending_" + item_id] = true
		inventory_manager.save_game()

func _claim_pending_secret_gallery_rewards() -> void:
	for item_id in ["triune_coda", "threefold_seal", "unwritten_star", "witness_lantern"]:
		var pending_key: String = "secret_gallery_reward_pending_" + str(item_id)
		if not bool(inventory_manager.puzzle_states.get(pending_key, false)):
			continue
		if inventory_manager.has_item(item_id) or inventory_manager.add_item(item_id):
			inventory_manager.puzzle_states.erase(pending_key)
			var reward_flag: String = "secret_gallery_reward_" + str(item_id)
			inventory_manager.record_event(reward_flag, "Exclusive gallery keepsake recovered: " + inventory_manager.item_name(item_id) + ".")
			if is_instance_valid(player):
				player.equipment_speed_bonus = inventory_manager.movement_bonus()
	inventory_manager.save_game()
	_update_inventory_ui()

func _open_ending_gallery() -> void:
	_refresh_secret_endings_unlocks()
	_claim_pending_secret_gallery_rewards()
	ending_gallery_restore_player = is_instance_valid(player) and player.is_physics_processing()
	if is_instance_valid(player):
		player.set_physics_process(false)
	if is_instance_valid(inventory_panel):
		inventory_panel.visible = false
	if is_instance_valid(journal_panel):
		journal_panel.visible = false
	if is_instance_valid(postgame_panel):
		postgame_panel.visible = false
	ending_gallery_selected = 0
	ending_gallery_panel.visible = true
	_refresh_ending_gallery_ui()

func _close_ending_gallery() -> void:
	ending_gallery_panel.visible = false
	if is_instance_valid(ambience_audio):
		ambience_audio.call("stop_secret_gallery_theme")
		if room_index == 21:
			ambience_audio.call("play_secret_gallery_theme", 4)
		else:
			ambience_audio.call("set_room_theme", room_index)
	if is_instance_valid(player):
		player.set_physics_process(ending_gallery_restore_player)
	ending_gallery_restore_player = false
	_update_journal_ui()

func _select_secret_ending(index: int) -> void:
	ending_gallery_selected = clampi(index, 0, 4)
	_refresh_ending_gallery_ui()

func _refresh_ending_gallery_ui() -> void:
	var flags := ["secret_ending_crownroot", "secret_ending_glass_choir", "secret_ending_nullstar", "secret_ending_fourth_unlocked", "unwritten_witness_complete"]
	var titles := ["THE ROOT REMEMBERS", "THE LAST TRUE REFLECTION", "THE QUIET BETWEEN STARS", "THE UNWRITTEN STAR", "THE FIRST WITNESS"]
	var descriptions := [
		"The Warden returns its crown to the buried garden. A new root of dawn grows where its throne stood. Music: A Crown Made of Spring.",
		"The Matron releases every stolen face. One clear mirror remains for the traveller. Music: A Thousand Clear Voices.",
		"The Archon extinguishes its final orbit. Beyond the dark, a small star begins to answer. Music: The Silence Between Suns.",
		"Root, reflection and star become one final memory. The fourth page was waiting for all three endings to be remembered. Music: The Unwritten Star.",
		"The First Witness waits beyond the fourth ending. Complete the three memory trials, then return to the throne. Music: A World Before Names."
	]
	for index in range(ending_gallery_buttons.size()):
		var unlocked := inventory_manager.has_quest_flag(str(flags[index]))
		ending_gallery_buttons[index].disabled = not unlocked
		ending_gallery_buttons[index].text = ("[x] " if unlocked else "[ ] ") + ["ROOT", "MIRROR", "STAR", "FOURTH", "WITNESS"][index]
	var selected_unlocked := inventory_manager.has_quest_flag(str(flags[ending_gallery_selected]))
	ending_gallery_title.text = titles[ending_gallery_selected] if selected_unlocked else "SEALED MEMORY"
	ending_gallery_description.text = descriptions[ending_gallery_selected] if selected_unlocked else "This page has not been written yet. Complete its secret boss ending to reveal the illustration, story and original musical theme."
	ending_gallery_status.text = "UNLOCKED · REPLAY AVAILABLE" if selected_unlocked else ("THREE ENDINGS REQUIRED" if ending_gallery_selected == 3 else ("COMPLETE THE THRONE TRIALS" if ending_gallery_selected == 4 else "DEFEAT THE SECRET KEEPER"))
	ending_gallery_image.texture = ending_gallery_textures[ending_gallery_selected] if selected_unlocked else null
	ending_gallery_replay_button.disabled = not selected_unlocked
	if ending_gallery_selected == 3 and inventory_manager.has_quest_flag("secret_ending_fourth_complete"):
		ending_gallery_status.text = "FOURTH ENDING COMPLETE · FIVE-STAGE REPLAY"
	elif ending_gallery_selected == 4 and inventory_manager.has_quest_flag("unwritten_witness_complete"):
		ending_gallery_status.text = "THE WITNESS REMEMBERED · REPLAY AVAILABLE"

func _replay_secret_ending() -> void:
	_refresh_secret_endings_unlocks()
	var flags := ["secret_ending_crownroot", "secret_ending_glass_choir", "secret_ending_nullstar", "secret_ending_fourth_unlocked", "unwritten_witness_complete"]
	if not inventory_manager.has_quest_flag(str(flags[ending_gallery_selected])):
		return
	ending_gallery_replay_index = ending_gallery_selected
	ending_gallery_replay_time = [9.0, 9.0, 9.0, 18.0, 22.0][ending_gallery_selected]
	ending_gallery_replay_elapsed = 0.0
	ending_gallery_replay_return_to_gallery = true
	ending_gallery_panel.visible = false
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_secret_gallery_theme", ending_gallery_replay_index)
	queue_redraw()

func _finish_secret_ending_replay() -> void:
	var replay_index := ending_gallery_replay_index
	if replay_index == 3 and not inventory_manager.has_quest_flag("secret_ending_fourth_complete"):
		inventory_manager.record_event("secret_ending_fourth_complete", "The Unwritten Star was witnessed through all five movements. The fourth page is now part of the traveller's remembered world.")
		_grant_secret_gallery_reward("unwritten_star", "secret_gallery_reward_unwritten_star")
	elif replay_index == 4 and not inventory_manager.has_quest_flag("unwritten_witness_complete"):
		inventory_manager.record_event("unwritten_witness_complete", "The First Witness completed the last remembrance. The Unwritten Throne now remembers the traveller.")
		_grant_secret_gallery_reward("witness_lantern", "secret_gallery_reward_witness_lantern")
	elif replay_index >= 0:
		var replay_names := ["The Root Remembers", "The Last True Reflection", "The Quiet Between Stars", "The Unwritten Star", "The First Witness"]
		inventory_manager.record_event("secret_ending_replayed_" + str(replay_index), "Revisited the secret ending gallery scene: " + replay_names[replay_index] + ".")
	ending_gallery_replay_index = -1
	if is_instance_valid(ambience_audio):
		ambience_audio.call("stop_secret_gallery_theme")
		if room_index == 21 and not ending_gallery_replay_return_to_gallery:
			ambience_audio.call("play_secret_gallery_theme", 4)
		else:
			ambience_audio.call("set_room_theme", room_index)
	if ending_gallery_replay_return_to_gallery:
		ending_gallery_panel.visible = true
		_refresh_ending_gallery_ui()
	else:
		ending_gallery_panel.visible = false
		if is_instance_valid(player):
			player.set_physics_process(true)
	ending_gallery_replay_return_to_gallery = true
	_update_journal_ui()
	inventory_manager.save_game()
	queue_redraw()

func _draw_secret_ending_replay() -> void:
	var index := clampi(ending_gallery_replay_index, 0, 4)
	var titles := ["THE ROOT REMEMBERS", "THE LAST TRUE REFLECTION", "THE QUIET BETWEEN STARS", "THE UNWRITTEN STAR", "THE FIRST WITNESS"]
	var captions := [
		"THE CROWN RETURNS TO THE GARDEN · A NEW ROOT OF DAWN",
		"EVERY LOST FACE IS RELEASED · ONE MIRROR REMAINS",
		"THE LAST ORBIT FALLS · A SMALL STAR ANSWERS",
		"THREE MEMORIES BECOME ONE · THE FOURTH PAGE OPENS",
		"THE LAST WITNESS REMEMBERS THE WORLD BEFORE NAMES"
	]
	var durations := [9.0, 9.0, 9.0, 18.0, 22.0]
	var fade_in := clampf(ending_gallery_replay_elapsed * 1.6, 0.0, 1.0)
	var fade_out := clampf(ending_gallery_replay_time * 1.6, 0.0, 1.0)
	var alpha := minf(fade_in, fade_out)
	var progress := clampf(ending_gallery_replay_elapsed / durations[index], 0.0, 1.0)
	draw_rect(Rect2(0, 0, 640, 360), Color(0.015, 0.01, 0.025, 0.96))
	draw_texture_rect(ending_gallery_textures[index], Rect2(80, 52, 480, 270), false, Color(1.0, 1.0, 1.0, alpha))
	draw_rect(Rect2(80, 52, 480, 270), Color(0.78, 0.69, 0.84, 0.8 * alpha), false, 2.0)
	draw_rect(Rect2(80, 52, 480, 25), Color(0.025, 0.02, 0.04, 0.74 * alpha))
	draw_string(ThemeDB.fallback_font, Vector2(90, 70), titles[index], HORIZONTAL_ALIGNMENT_CENTER, 460, 14, Color("#f0dfc0", alpha))
	draw_string(ThemeDB.fallback_font, Vector2(80, 344), captions[index], HORIZONTAL_ALIGNMENT_CENTER, 480, 9, Color("#e0d0e7", alpha))
	draw_rect(Rect2(80, 350, 480, 3), Color("#3d3049", alpha))
	draw_rect(Rect2(80, 350, 480.0 * progress, 3), Color("#d8c49c", alpha))
	if index == 3:
		var fourth_stage := mini(4, int(ending_gallery_replay_elapsed / 3.6))
		var stage_titles := ["THE ROOT AWAKENS", "THE MIRROR OPENS", "THE STAR FALLS", "THREE MEMORIES JOIN", "THE FOURTH PAGE IS WRITTEN"]
		for ring in range(4):
			var radius := 26.0 + float(ring) * 22.0 + sin(ending_gallery_replay_elapsed * 1.2 + ring) * 4.0
			draw_arc(Vector2(320, 188), radius, 0.0, TAU, 48, Color("#d8c49c", 0.46 * alpha), 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(150, 305), stage_titles[fourth_stage], HORIZONTAL_ALIGNMENT_CENTER, 340, 11, Color("#e8d9ed", alpha))
		for shard in range(12):
			var angle := TAU * float(shard) / 12.0 + ending_gallery_replay_elapsed * 0.22
			var point := Vector2(320, 188) + Vector2(cos(angle), sin(angle)) * (42.0 + progress * 84.0)
			draw_rect(Rect2(point.x - 2, point.y - 2, 4, 4), Color("#e7d6aa", alpha * 0.82))
	elif index == 4:
		var witness_stage := mini(5, int(ending_gallery_replay_elapsed / (22.0 / 6.0)))
		var witness_titles := ["THE CHAMBER REMEMBERS", "A FIGURE TAKES SHAPE", "THE THREE TRIALS ANSWER", "THE WITNESS SPEAKS", "THE LANTERN IS GIVEN", "A WORLD WITHOUT AN END"]
		var orbit_radius := 30.0 + progress * 95.0
		for orbit in range(3):
			var orbit_angle := ending_gallery_replay_elapsed * (0.25 + float(orbit) * 0.08) + TAU * float(orbit) / 3.0
			var orbit_point := Vector2(320, 188) + Vector2(cos(orbit_angle), sin(orbit_angle)) * orbit_radius
			draw_arc(Vector2(320, 188), orbit_radius, orbit_angle, orbit_angle + PI * 0.72, 30, Color("#c9b8e4", 0.55 * alpha), 2.0)
			draw_circle(orbit_point, 3.0 + alpha * 2.0, Color("#f0dfbd", alpha))
		draw_rect(Rect2(312, 142, 16, 48), Color("#d4c2e7", alpha))
		draw_circle(Vector2(320, 132), 11.0, Color("#e7d9ed", alpha))
		draw_string(ThemeDB.fallback_font, Vector2(140, 305), witness_titles[witness_stage], HORIZONTAL_ALIGNMENT_CENTER, 360, 11, Color("#e8d9ed", alpha))
	for particle in range(18):
		var angle := TAU * float(particle) / 18.0 + ending_gallery_replay_elapsed * 0.12
		var point := Vector2(320, 187) + Vector2(cos(angle), sin(angle)) * (112.0 + sin(ending_gallery_replay_elapsed + particle) * 9.0)
		draw_rect(Rect2(point.x, point.y, 2, 2), Color("#f0d7a4", alpha * 0.72))

func _advance_unwritten_trial(rune_index: int) -> void:
	if inventory_manager.has_quest_flag("unwritten_trials_complete"):
		message_label.text = "All three memories are already in harmony. The First Witness is ready."
		return
	var sequences: Array = [[0, 2, 1], [1, 0, 2, 1], [2, 1, 0, 2, 0]]
	var trial_names := ["ROOT", "REFLECTION", "STAR"]
	var stage := clampi(int(inventory_manager.puzzle_states.get("unwritten_trial_stage", 0)), 0, 2)
	var progress := clampi(int(inventory_manager.puzzle_states.get("unwritten_trial_progress", 0)), 0, sequences[stage].size() - 1)
	if rune_index == int(sequences[stage][progress]):
		progress += 1
		if progress >= sequences[stage].size():
			inventory_manager.puzzle_states["unwritten_trial_stage"] = stage + 1
			inventory_manager.puzzle_states["unwritten_trial_progress"] = 0
			inventory_manager.record_event("unwritten_trial_" + str(stage + 1), "Completed the " + trial_names[stage] + " remembrance trial in the Unwritten Throne.")
			message_label.text = trial_names[stage] + " MEMORY RESTORED."
			if stage == 2:
				inventory_manager.record_event("unwritten_trials_complete", "The Root, Reflection and Star trials answered together. The First Witness may now be approached.")
				message_label.text = "ALL THREE MEMORIES ANSWERED — RETURN TO THE FIRST WITNESS."
				ambience_audio.call("play_sfx", "final_chord")
			else:
				ambience_audio.call("play_sfx", "memory_reveal")
		else:
			inventory_manager.puzzle_states["unwritten_trial_progress"] = progress
			message_label.text = "%s MEMORY · %d / %d" % [trial_names[stage], progress, sequences[stage].size()]
			ambience_audio.call("play_sfx", "secret_chime")
	else:
		inventory_manager.puzzle_states["unwritten_trial_progress"] = 0
		message_label.text = "THE MEMORY FADES. The sequence begins again."
		ambience_audio.call("play_sfx", "mirror")
	inventory_manager.save_game()
	queue_redraw()

func _interact_first_witness() -> void:
	if not inventory_manager.has_quest_flag("unwritten_trials_complete"):
		var stage := int(inventory_manager.puzzle_states.get("unwritten_trial_stage", 0))
		var trial_names := ["ROOT", "REFLECTION", "STAR"]
		message_label.text = "FIRST WITNESS: Restore the three memories. Current trial: " + trial_names[mini(stage, 2)] + "."
		if not inventory_manager.has_quest_flag("unwritten_witness_intro"):
			inventory_manager.record_event("unwritten_witness_intro", "The First Witness asked for three memories: Root, Reflection and Star.")
		return
	if is_instance_valid(player):
		player.set_physics_process(false)
	ending_gallery_replay_index = 4
	ending_gallery_replay_time = 22.0
	ending_gallery_replay_elapsed = 0.0
	ending_gallery_replay_return_to_gallery = false
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_secret_gallery_theme", 4)
	queue_redraw()

func _draw_unwritten_throne() -> void:
	var pulse := 0.5 + 0.5 * sin(ambient_clock * 1.15)
	_draw_pixel_light(Vector2(320, 116), Color("#c5b4e8"), 0.72 + pulse * 0.18, 54.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(288, 82, 64, 64), Rect2(0, 21 * 32, 32, 32))
	var trial_points := [Vector2(180, 218), Vector2(320, 218), Vector2(460, 218)]
	var trial_stage := clampi(int(inventory_manager.puzzle_states.get("unwritten_trial_stage", 0)), 0, 3)
	var trial_progress := int(inventory_manager.puzzle_states.get("unwritten_trial_progress", 0))
	var trial_names := ["ROOT", "REFLECTION", "STAR"]
	for index in range(trial_points.size()):
		var point: Vector2 = trial_points[index]
		var complete := inventory_manager.has_quest_flag("unwritten_trial_" + str(index + 1))
		var active := index == trial_stage and not inventory_manager.has_quest_flag("unwritten_trials_complete")
		_draw_interactive_sprite(0, point, Vector2(42, 42), complete or active, float(index) * 1.1)
		draw_string(ThemeDB.fallback_font, point + Vector2(-23, 34), trial_names[index], HORIZONTAL_ALIGNMENT_CENTER, 46, 8, Color("#e2d5ee") if complete or active else Color("#8b8298"))
		if active and trial_progress > 0:
			draw_string(ThemeDB.fallback_font, point + Vector2(-8, -24), str(trial_progress), HORIZONTAL_ALIGNMENT_CENTER, 16, 8, Color("#f0e5c9"))
	_draw_first_witness_sprite(Vector2(320, 116), pulse)
	draw_string(ThemeDB.fallback_font, Vector2(220, 48), "THE UNWRITTEN THRONE", HORIZONTAL_ALIGNMENT_CENTER, 200, 12, Color("#e2d5ee"))
	draw_string(ThemeDB.fallback_font, Vector2(238, 290), "THREE MEMORIES · ONE WITNESS", HORIZONTAL_ALIGNMENT_CENTER, 164, 8, Color("#bfb1d0"))
	_draw_interactive_sprite(5, Vector2(320, 326), Vector2(40, 36), true, 0.6)
	draw_string(ThemeDB.fallback_font, Vector2(278, 352), "RETURN", HORIZONTAL_ALIGNMENT_CENTER, 84, 8, Color("#b9abc9"))
func _draw_first_witness_sprite(center: Vector2, pulse: float) -> void:
	var aura := Color("#d9c9ee", 0.10 + pulse * 0.08)
	draw_circle(center, 43.0 + pulse * 5.0, aura)
	draw_arc(center, 35.0 + pulse * 4.0, 0.0, TAU, 36, Color("#d8c8ed", 0.65), 2.0)
	draw_polygon(PackedVector2Array([center + Vector2(0, -31), center + Vector2(17, -17), center + Vector2(15, 8), center + Vector2(0, 20), center + Vector2(-15, 8), center + Vector2(-17, -17)]), PackedColorArray([Color("#d7c6e7"), Color("#9e8ab9"), Color("#75658f"), Color("#d8c7e7"), Color("#8f7da8"), Color("#bba9d0")]))
	draw_circle(center + Vector2(0, -19), 12.0, Color("#e8dced"))
	draw_rect(Rect2(center.x - 6, center.y - 20, 4, 3), Color("#4e4565"))
	draw_rect(Rect2(center.x + 2, center.y - 20, 4, 3), Color("#4e4565"))
	draw_rect(Rect2(center.x - 5, center.y - 2, 10, 4), Color("#f0dfbd"))
	draw_line(center + Vector2(-14, 4), center + Vector2(-25, 23), Color("#c7b5dd"), 5.0)
	draw_line(center + Vector2(14, 4), center + Vector2(25, 23), Color("#c7b5dd"), 5.0)
	draw_line(center + Vector2(-7, 18), center + Vector2(-10, 38), Color("#8c7aa7"), 5.0)
	draw_line(center + Vector2(7, 18), center + Vector2(10, 38), Color("#8c7aa7"), 5.0)
	draw_circle(center + Vector2(0, -44), 4.0 + pulse * 2.0, Color("#f0dfbd", 0.88))

func _toggle_journal() -> void:
	journal_mode = "field"
	journal_page = "field"
	journal_panel.visible = not journal_panel.visible
	if journal_panel.visible:
		_update_journal_ui()

func _toggle_bestiary_journal() -> void:
	journal_mode = "field"
	journal_page = "bestiary" if journal_page != "bestiary" else "field"
	journal_panel.visible = true
	_update_journal_ui()

func _toggle_ngplus_journal() -> void:
	if inventory_manager.new_game_plus_cycle() <= 0:
		message_label.text = "The New Game+ task journal appears after your first cycle begins."
		return
	journal_mode = "ngplus"
	journal_page = "field"
	journal_panel.visible = true
	_update_journal_ui()

func _update_ngplus_journal() -> void:
	var lines := PackedStringArray()
	var cycle := inventory_manager.new_game_plus_cycle()
	lines.append("NEW GAME+ · CYCLE %d" % cycle)
	lines.append("THE FIVEFOLD CROSSING")
	var companions := [
		["candle_wisp", "CANDLE WISP", "Touch its ember marker three times. Each answer restores one fragment.", "EMBER ORBIT"],
		["hush_moth", "HUSH MOTH", "Touch the wing sigils RIGHT → LEFT → CENTRE. A wrong note resets the sequence.", "WING TRAIL"],
		["rootling", "ROOTLING", "Raise its bond to TRUSTED (level 2), then interact with its root marker twice.", "ROOTSTEP"],
		["stone_listener", "STONE LISTENER", "Complete the three-light trial in the Afterglow Chamber, then return here.", "RESONANCE PULSE"],
		["veil_watcher", "VEIL WATCHER", "Restore Candle Wisp's memory first; the Watcher only speaks after the first ember.", "VEIL AFTERIMAGE"]
	]
	for entry in companions:
		var done := inventory_manager.has_quest_flag("ngplus_companion_" + str(entry[0]))
		lines.append(("[x] " if done else "[ ] ") + str(entry[1]))
		lines.append("    " + str(entry[2]))
	lines.append("")
	lines.append("MIRROR ORCHARD")
	lines.append(("[x] " if inventory_manager.has_quest_flag("ngplus_mirror_gate") else "[ ] ") + "Align mirrors RIGHT → LEFT → CENTRE.")
	lines.append("The orchard opens only after all five companion memories are restored.")
	lines.append("")
	lines.append("HEART OF AFTERGLOW · FINAL GUARDIAN")
	var sequence := _ngplus_boss_sequence()
	var rune_names := ["LEFT", "CENTRE", "RIGHT"]
	var pattern_text := ""
	for rune in sequence:
		pattern_text += (", " if not pattern_text.is_empty() else "") + rune_names[int(rune)]
	lines.append(("[x] " if inventory_manager.has_quest_flag("ngplus_boss_complete") else "[ ] ") + "Resolve the guardian: " + pattern_text + ".")
	lines.append("Difficulty: %s. The sequence changes with each cycle and difficulty." % ["STORY", "STANDARD", "ECLIPSE"][inventory_manager.difficulty_level()])
	lines.append("")
	lines.append("COMPANION BLESSINGS")
	for entry in companions:
		var reward_key := "ngplus_reward_" + str(entry[0])
		lines.append(("[x] " if bool(inventory_manager.puzzle_states.get(reward_key, false)) else "[ ] ") + str(entry[1]) + " · " + str(entry[3]))
	lines.append("Reward shards: %d" % int(inventory_manager.puzzle_states.get("ngplus_reward_shards", 0)))
	lines.append("")
	lines.append("THE SIXTH LIGHT · SECRET ENDING")
	lines.append(("[x] " if inventory_manager.has_quest_flag("ending_cycle_secret") else "[ ] ") + "Reach cycle 3+, discover all three secret chambers, complete five companion trials, finish the Afterglow page and resolve the guardian.")
	lines.append("Status: " + ("UNLOCKED" if inventory_manager.has_quest_flag("ending_cycle_secret") else "Keep exploring across later cycles."))
	journal_text.text = "\n".join(lines)

func _update_journal_ui() -> void:
	if not is_instance_valid(journal_text):
		return
	if is_instance_valid(journal_bestiary_card):
		journal_bestiary_card.visible = journal_page == "bestiary"
	if is_instance_valid(ngplus_journal_button):
		ngplus_journal_button.visible = inventory_manager.new_game_plus_cycle() > 0
	if journal_page == "bestiary":
		_update_bestiary_journal()
		return
	if journal_mode == "ngplus":
		_update_ngplus_journal()
		return
	var memory_flags := ["hidden_memory_wisp", "hidden_memory_moth", "hidden_memory_rootkeeper"]
	for index in range(journal_memory_buttons.size()):
		journal_memory_buttons[index].visible = inventory_manager.has_quest_flag(memory_flags[index])
	var lines := PackedStringArray()
	lines.append("FIELD JOURNAL")
	lines.append("OBJECTIVES")
	var goals := [
		["relic_sealed_relic", "Find the Sealed Relic"],
		["secret_boss_intro_18", "Witness the Crownroot Warden awaken"],
		["secret_boss_18_complete", "Defeat the Crownroot Warden"],
		["secret_ending_crownroot", "Unlock: The Root Remembers"],
		["secret_boss_intro_19", "Witness the Glass Choir Matron awaken"],
		["secret_boss_19_complete", "Defeat the Glass Choir Matron"],
		["secret_ending_glass_choir", "Unlock: The Last True Reflection"],
		["secret_boss_intro_20", "Witness the Nullstar Archon awaken"],
		["secret_boss_20_complete", "Defeat the Nullstar Archon"],
		["secret_ending_nullstar", "Unlock: The Quiet Between Stars"],
		["secret_ending_fourth_unlocked", "Unlock the hidden fourth page"],
		["secret_ending_fourth_complete", "Witness the Unwritten Star ending"],
		["secret_gallery_reward_triune_coda", "Claim the Triune Coda"],
		["secret_gallery_reward_threefold_seal", "Claim the Threefold Seal"],
		["secret_gallery_reward_unwritten_star", "Claim the Unwritten Star"],
		["unwritten_throne_found", "Find the Unwritten Throne"],
		["unwritten_trial_1", "Complete the First Witness trial: Root"],
		["unwritten_trial_2", "Complete the First Witness trial: Reflection"],
		["unwritten_trial_3", "Complete the First Witness trial: Star"],
		["unwritten_trials_complete", "Complete all three memory trials"],
		["unwritten_witness_complete", "Witness the First Witness finale"],
		["secret_gallery_reward_witness_lantern", "Claim the Witness Lantern"],
		["altar_awakened", "Awaken the forgotten altar"],
		["room_seen_1", "Explore the Rootbound Vestibule"],
		["secret_room_found", "Find the Veiled Reliquary"],
		["chest_reliquary_cache", "Open the hidden reliquary"],
		["field_study_complete", "Document three different presences"],
		["gallery_puzzle_solved", "Solve the Echo Gallery bells"],
		["archive_puzzle_solved", "Align the Rain Archive mirrors"],
		["archive_revelation", "Record the final mirror revelation"],
		["secret_path_revealed", "Learn the hidden passage from the Veil Watcher"],
		["silent_conservatory_found", "Discover the Silent Conservatory"],
		["silent_bloom_found", "Find the silent bloom"],
		["conservatory_secret_open", "Open the Root Hollow with two trusted companions"],
		["relic_dewglass_seed", "Recover the Dewglass Seed"],
		["relic_echo_thimble", "Recover the Echo Thimble"],
		["bond_rootling", "Earn the Rootling's trust"],
		["bond_hush_moth", "Earn the Hush Moth's trust"],
		["root_hollow_chorus_solved", "Complete the Root Ward and Echo Chime duet"],
		["relic_rootheart_lantern", "Recover the Rootheart Lantern"],
		["relic_mothsong_spindle", "Recover the Mothsong Spindle"],
		["root_hollow_memory_solved", "Play the three glass leaves in the correct order"],
		["relic_silver_fern_heart", "Recover the Silver Fern Heart"],
		["relic_hush_bell_fragment", "Recover the Hush Bell Fragment"],
		["root_hollow_fivefold_solved", "Complete the Fivefold Concordance with three trusted companions"],
		["relic_fivefold_seed", "Recover the Fivefold Seed"],
		["relic_concordance_compass", "Recover the Concordance Compass"],
		["root_observatory_found", "Discover the Rootbound Observatory"],
		["root_observatory_resonance", "Tune the three star-root pillars"],
		["relic_starroot_lens", "Recover the Starroot Lens"],
		["root_observatory_concordance", "Call the Concordance Pulse with all five trusted companions"],
		["first_dawn_vault_found", "Discover the First Dawn Vault"],
		["rootbound_final_chord", "Restore the three memories in the First Dawn Vault"],
		["relic_nightroot_crown", "Recover the Nightroot Crown"],
		["relic_first_dawn_seed", "Recover the First Dawn Seed"],
		["relic_last_star_fragment", "Recover the Last Star Fragment"],
		["keeper_wake_found", "Discover the Keeper’s Wake"],
		["rootkeeper_trial_solved", "Complete the five companion seals"],
		["rootkeeper_words", "Hear the Rootkeeper’s final truth"],
		["relic_keeper_thread", "Recover the Keeper Thread"],
		["unwritten_room_found", "Enter the Unwritten Room"],
		["rootbound_ending_complete", "Complete the first dawn remembrance"],
		["relic_dawn_remnant", "Recover the Dawn Remnant"],
		["rootkeeper_companion_refrain", "Hear the five companions speak through the Rootkeeper"],
		["hidden_memory_wisp", "Find the Candle Wisp’s hidden memory"],
		["hidden_memory_moth", "Find the Hush Moth’s hidden memory"],
		["hidden_memory_rootkeeper", "Find the Rootkeeper’s oldest promise"],
		["rootkeeper_secret_vow", "Accept the unwritten vow"],
		["ending_memory", "Complete The First Dawn ending"],
		["ending_release", "Complete The Returning Voices ending"],
		["ending_secret", "Complete The Unwritten Keeper secret ending"],
		["ending_credits_seen", "Watch the final credits"],
		["afterglow_room_found", "Enter the Afterglow Chamber after an ending"],
		["afterglow_page_read", "Read the final page beyond the known rooms"],
		["afterglow_trial_echo", "Complete the three-light sequence in the Afterglow Chamber"],
		["afterglow_trial_bonds", "Complete the Devoted companions trial"],
		["afterglow_trial_final", "Complete the final page trial after recording all endings"],
		["creature_candle_wisp", "Observe the Candle Wisp"],
		["creature_hush_moth", "Observe the Hush Moth"],
		["creature_rootling", "Observe the Rootling"],
		["creature_stone_listener", "Observe the Stone Listener"],
		["creature_veil_watcher", "Observe the Veil Watcher"],
		["dialogue_candle_wisp", "Speak with the Candle Wisp"],
		["dialogue_hush_moth", "Speak with the Hush Moth"],
		["dialogue_rootling", "Speak with the Rootling"],
		["dialogue_stone_listener", "Speak with the Stone Listener"],
		["dialogue_veil_watcher", "Speak with the Veil Watcher"]
	]
	for goal in goals:
		lines.append(("[x] " if inventory_manager.has_quest_flag(str(goal[0])) else "[ ] ") + str(goal[1]))
	lines.append("")
	lines.append("")
	lines.append("SECRET BOSSES · FIELD NOTES")
	var secret_boss_lore := [
		["CROWNROOT WARDEN", "Born from the roots beneath the first buried crown. Its thorns defend a memory that was never meant to be owned.", "secret_boss_18_complete"],
		["GLASS CHOIR MATRON", "A choir of reflections folded into one keeper. Each crystal shard holds a face the chamber tried to forget.", "secret_boss_19_complete"],
		["NULLSTAR ARCHON", "Last cantor of the starless ring. It guarded the silence between the final star and the first new light.", "secret_boss_20_complete"]
	]
	for entry in secret_boss_lore:
		lines.append(str(entry[0]) + " · " + ("DEFEATED" if inventory_manager.has_quest_flag(str(entry[2])) else "UNRESOLVED"))
		lines.append(str(entry[1]))
		lines.append("")
	lines.append("SECRET ENDINGS")
	lines.append(("[x] " if inventory_manager.has_quest_flag("secret_ending_crownroot") else "[ ] ") + "The Root Remembers")
	lines.append(("[x] " if inventory_manager.has_quest_flag("secret_ending_glass_choir") else "[ ] ") + "The Last True Reflection")
	lines.append(("[x] " if inventory_manager.has_quest_flag("secret_ending_nullstar") else "[ ] ") + "The Quiet Between Stars")
	lines.append(("[x] " if inventory_manager.has_quest_flag("secret_ending_fourth_complete") else "[ ] ") + "The Unwritten Star · " + ("AVAILABLE" if inventory_manager.has_quest_flag("secret_ending_fourth_unlocked") else "SEALED"))
	lines.append("Gallery keepsakes: Triune Coda · Threefold Seal · Unwritten Star")
	lines.append("UNWRITTEN THRONE · MEMORY SEQUENCES")
	lines.append("ROOT: LEFT → RIGHT → CENTRE")
	lines.append("REFLECTION: CENTRE → LEFT → RIGHT → CENTRE")
	lines.append("STAR: RIGHT → CENTRE → LEFT → RIGHT → LEFT")
	lines.append(("[x] " if inventory_manager.has_quest_flag("unwritten_trials_complete") else "[ ] ") + "Unwritten Throne trials · " + ("COMPLETE" if inventory_manager.has_quest_flag("unwritten_trials_complete") else "INCOMPLETE"))
	lines.append(("[x] " if inventory_manager.has_quest_flag("unwritten_witness_complete") else "[ ] ") + "The First Witness · " + ("REMEMBERED" if inventory_manager.has_quest_flag("unwritten_witness_complete") else "UNSEEN"))
	lines.append("")
	lines.append("RELATIONSHIPS")
	for creature_id in ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]:
		var level := inventory_manager.relationship_level(creature_id)
		lines.append("· %s: %s" % [creature_id.replace("_", " ").capitalize(), ["Unknown", "Familiar", "Trusted", "Devoted"][clampi(level, 0, 3)]])
	lines.append("")
	lines.append("RECENT NOTES")
	var start := maxi(0, inventory_manager.journal_entries.size() - 5)
	for index in range(start, inventory_manager.journal_entries.size()):
		lines.append("· " + inventory_manager.journal_entries[index])
	journal_text.text = "\n".join(lines)

func _notify_bestiary_discovery(title: String, rare_lore: bool = false) -> void:
	bestiary_notification_time = 3.6
	if is_instance_valid(message_label):
		message_label.text = ("NEW BESTIARY LORE · " if rare_lore else "NEW BESTIARY ENTRY · ") + title
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_sfx", "bestiary_lore" if rare_lore else "bestiary_discovery")

func _record_bestiary_entry(flag: String, title: String, description: String) -> void:
	if inventory_manager.has_quest_flag(flag):
		return
	inventory_manager.record_event(flag, description)
	_notify_bestiary_discovery(title)
	_claim_bestiary_completion_reward()
	if journal_panel.visible and journal_page == "bestiary":
		_update_journal_ui()

func _record_bestiary_room_discovery() -> void:
	if room_index == 13:
		_record_bestiary_entry("bestiary_seen_afterglow_guardian", "AFTERGLOW GUARDIAN", "A presence answered from the Heart of Afterglow. Its form changes with the remembered sequence.")
	elif room_index >= 15 and room_index <= 17:
		var arena_names := ["THE ROOT-CROWNED", "THE MIRROR ABBESS", "THE ECLIPSE SERAPH"]
		_record_bestiary_entry("bestiary_seen_arena_" + str(room_index), arena_names[room_index - 15], "First encounter recorded: " + arena_names[room_index - 15] + " in " + ROOM_NAMES[room_index] + ".")
	elif room_index >= 18 and room_index <= 20:
		var secret_names := ["CROWNROOT WARDEN", "GLASS CHOIR MATRON", "NULLSTAR ARCHON"]
		_record_bestiary_entry("bestiary_seen_secret_" + str(room_index), secret_names[room_index - 18], "First encounter recorded: " + secret_names[room_index - 18] + " in " + ROOM_NAMES[room_index] + ".")

func _bestiary_visible_indices() -> Array[int]:
	var result: Array[int] = []
	var groups := {"all": [0, 1, 2, 3, 4, 5, 6, 7, 8, 9], "creatures": [0, 1, 2], "arena": [3, 4, 5], "secret": [6, 7, 8], "guardian": [9]}
	var candidates: Array = groups.get(journal_bestiary_filter, groups["all"])
	var lore_ids := ["hollowling", "thorn_stalker", "ash_wraith", "root_crowned", "mirror_abbess", "eclipse_seraph", "crownroot_warden", "glass_choir_matron", "nullstar_archon", "afterglow_guardian"]
	for candidate in candidates:
		var index := int(candidate)
		if journal_bestiary_lore_page and inventory_manager.has_quest_flag("bestiary_lore_" + lore_ids[index]):
			result.append(index)
		elif not journal_bestiary_lore_page:
			result.append(index)
	return result

func _animate_bestiary_selection(next_index: int) -> void:
	if not is_instance_valid(journal_bestiary_portrait):
		journal_bestiary_index = next_index
		_update_journal_ui()
		return
	var hide_tween := create_tween()
	hide_tween.tween_property(journal_bestiary_portrait, "scale", Vector2(0.52, 0.52), 0.10).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	hide_tween.tween_callback(_apply_bestiary_selection.bind(next_index))

func _apply_bestiary_selection(next_index: int) -> void:
	journal_bestiary_index = next_index
	_update_journal_ui()

func _cycle_bestiary_filter() -> void:
	var filters := ["all", "creatures", "arena", "secret", "guardian"]
	var next_index := posmod(filters.find(journal_bestiary_filter) + 1, filters.size())
	journal_bestiary_filter = filters[next_index]
	var visible_indices := _bestiary_visible_indices()
	if not visible_indices.is_empty():
		_animate_bestiary_selection(visible_indices[0])
	else:
		_update_journal_ui()

func _toggle_bestiary_lore_pages() -> void:
	journal_bestiary_lore_page = not journal_bestiary_lore_page
	var visible_indices := _bestiary_visible_indices()
	if not visible_indices.is_empty():
		_animate_bestiary_selection(visible_indices[0])
	else:
		_update_journal_ui()

func _step_bestiary_selection(direction: int) -> void:
	var visible_indices := _bestiary_visible_indices()
	if visible_indices.is_empty():
		return
	var current_position := visible_indices.find(journal_bestiary_index)
	if current_position < 0:
		current_position = 0
	_animate_bestiary_selection(visible_indices[posmod(current_position + direction, visible_indices.size())])

func _update_bestiary_portrait() -> void:
	if not is_instance_valid(journal_bestiary_portrait):
		return
	var ids := ["hollowling", "thorn_stalker", "ash_wraith", "root_crowned", "mirror_abbess", "eclipse_seraph", "crownroot_warden", "glass_choir_matron", "nullstar_archon", "afterglow_guardian"]
	var names := ["HOLLOWLING", "THORN STALKER", "ASH WRAITH", "THE ROOT-CROWNED", "THE MIRROR ABBESS", "THE ECLIPSE SERAPH", "CROWNROOT WARDEN", "GLASS CHOIR MATRON", "NULLSTAR ARCHON", "AFTERGLOW GUARDIAN"]
	var seen_flags := ["bestiary_seen_hollowling", "bestiary_seen_thorn", "bestiary_seen_wraith", "bestiary_seen_arena_15", "bestiary_seen_arena_16", "bestiary_seen_arena_17", "bestiary_seen_secret_18", "bestiary_seen_secret_19", "bestiary_seen_secret_20", "bestiary_seen_afterglow_guardian"]
	var defeated_flags := [["enemy_defeated_hollowling_03", "enemy_defeated_hollowling_06"], ["enemy_defeated_thorn_stalker_04", "enemy_defeated_thorn_stalker_07"], ["enemy_defeated_ash_wraith_05", "enemy_defeated_ash_wraith_08"], ["arena_boss_15_complete"], ["arena_boss_16_complete"], ["arena_boss_17_complete"], ["secret_boss_18_complete"], ["secret_boss_19_complete"], ["secret_boss_20_complete"], ["ngplus_boss_complete"]]
	var index := clampi(journal_bestiary_index, 0, ids.size() - 1)
	var seen := inventory_manager.has_quest_flag(seen_flags[index])
	var defeated := false
	for flag in defeated_flags[index]:
		if inventory_manager.has_quest_flag(str(flag)):
			defeated = true
			break
	var asset_path := "res://assets/bestiary/" + str(ids[index]) + "_atlas.svg"
	var bestiary_atlas := load(asset_path) as Texture2D
	var bestiary_frame_texture := AtlasTexture.new()
	bestiary_frame_texture.atlas = bestiary_atlas
	bestiary_frame_texture.region = Rect2(0, 0, 64, 64)
	journal_bestiary_portrait.texture = bestiary_frame_texture
	journal_bestiary_portrait.modulate = Color.WHITE if seen else Color(0.20, 0.19, 0.25, 1.0)
	journal_bestiary_title.text = str(names[index]) + "\n" + ("COMPLETE · ORIGIN REVEALED" if defeated else ("FIELD NOTES" if seen else "UNDISCOVERED"))
	var visible_indices := _bestiary_visible_indices()
	journal_bestiary_previous_button.disabled = visible_indices.size() <= 1
	journal_bestiary_next_button.disabled = visible_indices.size() <= 1
	journal_bestiary_filter_button.text = journal_bestiary_filter.to_upper() + " · FILTER"
	journal_bestiary_lore_button.text = "ORIGIN PAGES" if journal_bestiary_lore_page else "SEALED PAGES"
	journal_bestiary_portrait.pivot_offset = Vector2(32, 32)
	journal_bestiary_portrait.scale = Vector2(0.82, 0.82)
	var reveal_tween := create_tween()
	reveal_tween.tween_property(journal_bestiary_portrait, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _update_bestiary_portrait_animation() -> void:
	if not is_instance_valid(journal_bestiary_portrait) or journal_bestiary_portrait.texture == null:
		return
	var seen_flags := ["bestiary_seen_hollowling", "bestiary_seen_thorn", "bestiary_seen_wraith", "bestiary_seen_arena_15", "bestiary_seen_arena_16", "bestiary_seen_arena_17", "bestiary_seen_secret_18", "bestiary_seen_secret_19", "bestiary_seen_secret_20", "bestiary_seen_afterglow_guardian"]
	var seen := inventory_manager.has_quest_flag(seen_flags[clampi(journal_bestiary_index, 0, seen_flags.size() - 1)])
	var frame := 0
	if seen:
		var cycle := fposmod(ambient_clock, 4.8)
		if cycle < 1.8:
			frame = 0
		elif cycle < 3.0:
			frame = 1 + posmod(int(floor((cycle - 1.8) * 2.5)), 3)
		else:
			frame = 4 + posmod(int(floor((cycle - 3.0) * 3.2)), 2)
		var pulse := 0.94 + 0.06 * sin(ambient_clock * 5.0)
		journal_bestiary_portrait.modulate = Color(pulse, pulse, pulse, 1.0)
	else:
		frame = 0
	var current_frame_texture := journal_bestiary_portrait.texture as AtlasTexture
	if current_frame_texture != null:
		current_frame_texture.region = Rect2(frame * 64, 0, 64, 64)

func _update_bestiary_journal() -> void:
	_sync_bestiary_trophies()
	_claim_bestiary_completion_reward()
	var lines := PackedStringArray()
	lines.append("BESTIARY · FIELD ENCYCLOPEDIA")
	lines.append("First encounter opens field notes; victory completes the record.")
	lines.append("FILTER · " + journal_bestiary_filter.to_upper() + (" · ORIGIN PAGES" if journal_bestiary_lore_page else ""))
	lines.append("")
	var entries := [
		{"name":"HOLLOWLING","seen":"bestiary_seen_hollowling","defeated":["enemy_defeated_hollowling_03","enemy_defeated_hollowling_06"],"first":"A hollow-bodied pursuer was observed in the Echo Gallery or Rootbound Observatory.","full":"VITALITY · 3 HP. Pursues within 190 px at about 21 px/s. At close range it prepares a short dash after a 0.58 s wind-up; cooldown about 1.8 s, recovery about 0.72 s. VISUALS · idle, wind-up, hit flash and dissolving death frames. WEAKNESS · cast after its attack, during recovery; Ember Locket or Sealed Relic deals 2 damage instead of 1. REWARD · 2 Ash Shards and Ashglass Heart; a full satchel sends the relic to pending rewards."},
		{"name":"THORN STALKER","seen":"bestiary_seen_thorn","defeated":["enemy_defeated_thorn_stalker_04","enemy_defeated_thorn_stalker_07"],"first":"A thorn-crowned hunter was observed in the Rain Archive or First Dawn Vault.","full":"VITALITY · 4 HP. Pursues at about 27 px/s. ATTACK · 0.72 s wind-up, then a targeted thorn shard at 105 px/s with 1.7 s lifetime; cooldown about 2 s and recovery about 0.72 s. VISUALS · three crown spikes, bright eyes, wind-up ring, hit flash and dissolve. WEAKNESS · leave the projectile line, then cast during recovery; Ember Locket or Sealed Relic deals 2 damage. REWARD · 3 Ash Shards and Thornbound Sigil; full satchel stores the relic as pending."},
		{"name":"ASH WRAITH","seen":"bestiary_seen_wraith","defeated":["enemy_defeated_ash_wraith_05","enemy_defeated_ash_wraith_08"],"first":"A pale veil-shape was observed in the Silent Conservatory or Keeper’s Wake.","full":"VITALITY · 3 HP in room 5, 4 HP in room 8. Moves at about 18 px/s. ATTACK · 0.9 s wind-up, then a veil-step beyond the player's position; a close landing can strike. Cooldown about 1.8 s, recovery about 0.72 s. VISUALS · drifting arc, pale eyes, wind-up flash and dissolving motes. WEAKNESS · leave the marked landing point, then cast during recovery; Ember Locket or Sealed Relic deals 2 damage. REWARD · 4 Ash Shards and Wraithveil Cloak; full satchel stores the relic as pending."},
		{"name":"THE ROOT-CROWNED","seen":"bestiary_seen_arena_15","defeated":["arena_boss_15_complete"],"first":"The keeper of the Root Cathedral has awakened. Its sealed aspect remains unknown.","full":"ARENA · The Root Cathedral (15). VITALITY · Story 8, Standard 10, Eclipse 12 HP. PHASES · thresholds above 2/3, above 1/3, then final third; flawless play can awaken phase IV at 2 HP or less. ATTACKS · Root Bloom (radial pulse), Root Lash (cross-shaped root lanes), Seedfall (falling seed pattern). VISUALS · green four-frame atlas, idle / telegraph / hit; crown and root-lane arena motifs. WEAKNESS · strike after wind-up; Ember Locket or Sealed Relic deals 2 damage. REWARDS · Verdant Heart; flawless victory also grants Crownroot Essence. Victory opens its hidden chamber."},
		{"name":"THE MIRROR ABBESS","seen":"bestiary_seen_arena_16","defeated":["arena_boss_16_complete"],"first":"A reflected keeper watches from the Glass Ossuary. Its attacks are being studied.","full":"ARENA · The Glass Ossuary (16). VITALITY · Story 8, Standard 10, Eclipse 12 HP. PHASES · three vitality bands; flawless play can reveal phase IV at 2 HP or less. ATTACKS · Mirror Lance (aimed line), Mirror Split (diagonal crossing shards), Shard Rain (falling glass). VISUALS · pale-blue four-frame atlas, mirror pillars and orbiting shards. WEAKNESS · cast after its telegraph resolves; Ember Locket or Sealed Relic deals 2 damage. REWARDS · Prism of Silence; flawless victory also grants The Abbess’s True Reflection. Victory opens The Shattered Reflection."},
		{"name":"THE ECLIPSE SERAPH","seen":"bestiary_seen_arena_17","defeated":["arena_boss_17_complete"],"first":"The eclipse keeper has been encountered in the final arena. Its complete pattern is not yet known.","full":"ARENA · The Eclipse Crucible (17). VITALITY · Story 8, Standard 10, Eclipse 12 HP. PHASES · three vitality bands; flawless play can reveal phase IV at 2 HP or less. ATTACKS · Eclipse Wave (expanding field), Cross (intersecting lanes), Starfall (targeted impact). VISUALS · rose-red four-frame atlas, orbiting eclipse shards and dark crucible pillars. WEAKNESS · cast after its telegraph resolves; Ember Locket or Sealed Relic deals 2 damage. REWARDS · Eclipse Mantle; flawless victory also grants Seraph Starheart. Victory opens The Starless Choir."},
		{"name":"CROWNROOT WARDEN","seen":"bestiary_seen_secret_18","defeated":["secret_boss_18_complete"],"first":"A buried crown has awakened in The Crownroot Reliquary. Its three-phase form is still unknown.","full":"CHAMBER · The Crownroot Reliquary (18). VITALITY · 12 HP, three phases (12–9, 8–5, 4–1). ATTACKS · Crown Bloom (radial pulse), Thorn Arc (diagonal sweep), Root Cage (narrow central trap); patterns become denser in later phases. VISUALS · green 12-frame SVG atlas, root crown, wind-up and hit states. WEAKNESS · evade the telegraph, then cast after the attack; Ember Locket or Sealed Relic deals 2 damage. REWARDS · Crownroot Warden relic and The Root Remembers; LEFT → CENTRE → RIGHT runes grant Crownroot Tear."},
		{"name":"GLASS CHOIR MATRON","seen":"bestiary_seen_secret_19","defeated":["secret_boss_19_complete"],"first":"A many-voiced reflection waits in The Shattered Reflection.","full":"CHAMBER · The Shattered Reflection (19). VITALITY · 12 HP, three phases. ATTACKS · Glass Chorus (radial glass pulse), Mirror Step (strike at the recorded target), Shard Hymn (crossing diagonal lanes). Later phases mix all three. VISUALS · icy-blue 12-frame SVG atlas, crystal silhouette and shard telegraphs. WEAKNESS · leave the recorded target and diagonal lanes; cast after wind-up; Ember Locket or Sealed Relic deals 2 damage. REWARDS · Glass Choir Matron relic and The Last True Reflection; RIGHT → LEFT → CENTRE grants Abbess Mirrorheart."},
		{"name":"NULLSTAR ARCHON","seen":"bestiary_seen_secret_20","defeated":["secret_boss_20_complete"],"first":"A keeper of the starless ring has appeared in The Starless Choir.","full":"CHAMBER · The Starless Choir (20). VITALITY · 12 HP, three phases. ATTACKS · Null Pulse (radial pulse), Void Orbit (dangerous circular ring), Starfall (targeted impact around the recorded position). Later phases combine patterns. VISUALS · violet 12-frame SVG atlas, orbiting void geometry and star-like hit flash. WEAKNESS · avoid the pulse radius, orbit ring and marked Starfall point; cast after wind-up; Ember Locket or Sealed Relic deals 2 damage. REWARDS · Nullstar Archon relic and The Quiet Between Stars; CENTRE → RIGHT → LEFT grants Seraph Choir Ember."},
		{"name":"AFTERGLOW GUARDIAN","seen":"bestiary_seen_afterglow_guardian","defeated":["ngplus_boss_complete"],"first":"A guardian answers from the Heart of Afterglow. Its three remembered forms have appeared, but the full trial remains sealed.","full":"ARENA · Heart of Afterglow (13). This is a rune-and-companion trial, not an HP damage boss. PHASES · sequence progress shifts the forms ROOTKEEPER ECHO, MIRROR MATRIARCH and AFTERGLOW GUARDIAN. ATTACKS · I: Root Bloom / Root Lash; II: Mirror Lance / Mirror Split; III: Eclipse Wave / Cross / Seeking. TELEGRAPHS · about 1.25 s in phase I and 1.05 s later; intervals shorten from about 5 s to 3.1 s, with difficulty modifiers. WEAKNESS · follow the current NG+ journal sequence; matching runes and bonded companion strikes advance the trial. REWARD · Afterglow Crown and a cycle reward shard; cycle 3+ with all other requirements may unlock Sixth Light."}
	]
	var origin_ids := ["hollowling", "thorn_stalker", "ash_wraith", "root_crowned", "mirror_abbess", "eclipse_seraph", "crownroot_warden", "glass_choir_matron", "nullstar_archon", "afterglow_guardian"]
	var discovered_count := 0
	var defeated_count := 0
	var origin_count := 0
	for entry_index in range(entries.size()):
		var progress_entry: Dictionary = entries[entry_index]
		if inventory_manager.has_quest_flag(str(progress_entry.seen)):
			discovered_count += 1
		var progress_defeated := false
		for defeat_flag in progress_entry.defeated:
			if inventory_manager.has_quest_flag(str(defeat_flag)):
				progress_defeated = true
				break
		if progress_defeated:
			defeated_count += 1
			if inventory_manager.has_quest_flag("bestiary_lore_" + origin_ids[entry_index]):
				origin_count += 1
	var completion := int(round(float(discovered_count) * 100.0 / float(entries.size())))
	lines.insert(2, "DISCOVERY · %d / %d  ·  %d%% COMPLETE" % [discovered_count, entries.size(), completion])
	lines.append("COMBAT RECORDS · %d / %d  · ORIGINS · %d / %d" % [defeated_count, entries.size(), origin_count, entries.size()])
	for threshold in [25, 50, 75, 100]:
		var achievement_flag := "bestiary_achievement_%d" % threshold
		if completion >= threshold and not inventory_manager.has_quest_flag(achievement_flag):
			inventory_manager.record_event(achievement_flag, "Bestiary achievement unlocked: %d%% discovery." % threshold)
			ambience_audio.call("play_sfx", "bestiary_achievement")
			message_label.text = "BESTIARY ACHIEVEMENT · %d%%" % threshold
	var achievement_count := 0
	for threshold in [25, 50, 75, 100]:
		if inventory_manager.has_quest_flag("bestiary_achievement_%d" % threshold):
			achievement_count += 1
	lines.append("ACHIEVEMENTS · %d / 4 DISCOVERY MILESTONES" % achievement_count)
	lines.append("")
	var origin_records := {
		"HOLLOWLING": "It formed where the first traveller's shadow was cut away from its owner. The hollow in its chest is the shape of that missing shadow.",
		"THORN STALKER": "It grew from the Rain Archive's first broken index. Each thorn is a page-number from a memory the archive refused to keep.",
		"ASH WRAITH": "It is the last warmth of a candle extinguished before the Conservatory was built; its veil repeats the shape of that vanished flame.",
		"THE ROOT-CROWNED": "The crown was once a seed planted beneath the Cathedral. It learned to imitate a keeper after hearing generations of footsteps above it.",
		"THE MIRROR ABBESS": "The Abbess began as one reflection that refused to disappear when its glass was shattered. The choir of shards slowly gave it a voice.",
		"THE ECLIPSE SERAPH": "It was shaped from the shadow cast by the first star in the Crucible. Its wings are fragments of the light it could not contain.",
		"CROWNROOT WARDEN": "The Warden grew around the first buried crown, not to rule the garden but to keep its oldest promise from being unearthed.",
		"GLASS CHOIR MATRON": "The Matron is a chorus of forgotten faces compressed into one crystal body; every shard preserves a different memory.",
		"NULLSTAR ARCHON": "The Archon guarded the silent interval between the last extinguished star and the first light that followed it.",
		"AFTERGLOW GUARDIAN": "The Guardian is the combined echo of three completed cycles. It changes form because no single memory can contain the whole of it."
	}
	var visible_indices := _bestiary_visible_indices()
	for entry_index in range(entries.size()):
		if not visible_indices.has(entry_index):
			continue
		var entry: Dictionary = entries[entry_index]
		if not inventory_manager.has_quest_flag(str(entry.seen)):
			lines.append("UNRECORDED PRESENCE")
			lines.append("A field record appears after the first encounter in its domain.")
			lines.append("")
			continue
		var defeated := false
		for flag in entry.defeated:
			if inventory_manager.has_quest_flag(str(flag)):
				defeated = true
				break
		lines.append(str(entry.name) + (" · COMPLETE" if defeated else " · FIELD NOTES"))
		lines.append(str(entry.full) if defeated else str(entry.first) + "\nFurther combat details and rewards are recorded after victory.")
		if defeated:
			var lore_flag := "bestiary_lore_" + str(origin_ids[entry_index])
			if not inventory_manager.has_quest_flag(lore_flag):
				inventory_manager.record_event(lore_flag, "Rare origin recovered: " + str(entry.name) + ". " + str(origin_records[entry.name]))
				_notify_bestiary_discovery(str(entry.name), true)
			if inventory_manager.has_quest_flag(lore_flag):
				lines.append("RARE ORIGIN · " + str(origin_records[entry.name]))
		lines.append("")
	if journal_bestiary_lore_page:
		lines.append("ORIGIN ARCHIVE · only recovered pages are listed above.")
	lines.append("ATLAS PREVIEW · PORTRAIT → PHASE I → PHASE II → PHASE III → ATTACK A → ATTACK B.")
	lines.append("RECORDS COMPLETE · DEFEAT EACH PRESENCE TO REVEAL ITS FULL ENTRY.")
	journal_text.text = "\n".join(lines)
	_update_bestiary_portrait()

func _init_hostile_creatures() -> void:
	hostile_creatures = [
		{"id":"hollowling_03","name":"Hollowling","kind":"hollowling","room":3,"origin":Vector2(470,190),"position":Vector2(470,190),"hp":3,"max_hp":3,"phase":0.0,"cooldown":0.8,"windup":0.0,"alive":true},
		{"id":"thorn_stalker_04","name":"Thorn Stalker","kind":"thorn","room":4,"origin":Vector2(430,190),"position":Vector2(430,190),"hp":4,"max_hp":4,"phase":0.0,"cooldown":1.1,"windup":0.0,"alive":true},
		{"id":"ash_wraith_05","name":"Ash Wraith","kind":"wraith","room":5,"origin":Vector2(500,170),"position":Vector2(500,170),"hp":3,"max_hp":3,"phase":0.0,"cooldown":1.5,"windup":0.0,"alive":true},
		{"id":"hollowling_06","name":"Hollowling","kind":"hollowling","room":6,"origin":Vector2(470,210),"position":Vector2(470,210),"hp":3,"max_hp":3,"phase":0.0,"cooldown":1.2,"windup":0.0,"alive":true},
		{"id":"thorn_stalker_07","name":"Thorn Stalker","kind":"thorn","room":7,"origin":Vector2(440,180),"position":Vector2(440,180),"hp":4,"max_hp":4,"phase":0.0,"cooldown":1.0,"windup":0.0,"alive":true},
		{"id":"ash_wraith_08","name":"Ash Wraith","kind":"wraith","room":8,"origin":Vector2(490,180),"position":Vector2(490,180),"hp":4,"max_hp":4,"phase":0.0,"cooldown":1.3,"windup":0.0,"alive":true}
	]
	for enemy in hostile_creatures:
		if inventory_manager.has_quest_flag("enemy_defeated_" + str(enemy.id)):
			enemy.alive = false
func _init_creatures() -> void:
	creatures = [
		{"id": "candle_wisp", "name": "Candle Wisp", "room": 0, "kind": "wisp", "origin": Vector2(220, 160), "position": Vector2(220, 160), "phase": 0.0, "discovered": false},
		{"id": "hush_moth", "name": "Hush Moth", "room": 0, "kind": "moth", "origin": Vector2(430, 132), "position": Vector2(430, 132), "phase": 0.0, "discovered": false},
		{"id": "rootling", "name": "Rootling", "room": 1, "kind": "rootling", "origin": Vector2(310, 245), "position": Vector2(310, 245), "phase": 0.0, "discovered": false},
		{"id": "stone_listener", "name": "Stone Listener", "room": 2, "kind": "listener", "origin": Vector2(420, 170), "position": Vector2(420, 170), "phase": 0.0, "discovered": false},
		{"id": "veil_watcher", "name": "Veil Watcher", "room": 2, "kind": "watcher", "origin": Vector2(180, 190), "position": Vector2(180, 190), "phase": 0.0, "discovered": false}
	]
	for creature in creatures:
		creature.discovered = inventory_manager.has_quest_flag("creature_" + str(creature.id))

func _update_creatures(delta: float) -> void:
	for creature in creatures:
		creature.phase = float(creature.phase) + delta
		var pos: Vector2 = creature.position
		var origin: Vector2 = creature.origin
		match str(creature.kind):
			"wisp":
				pos = origin + Vector2(cos(float(creature.phase) * 0.8) * 24.0, sin(float(creature.phase) * 1.4) * 12.0)
			"rootling":
				pos.x = origin.x + sin(float(creature.phase) * 0.7) * 46.0
				pos.y = origin.y + sin(float(creature.phase) * 1.4) * 3.0
				if room_index == int(creature.room) and pos.distance_to(player.global_position) < 72.0:
					pos.x += signf(pos.x - player.global_position.x) * delta * 22.0
			"listener":
				if room_index == int(creature.room) and pos.distance_to(player.global_position) < 150.0:
					pos = pos.move_toward(player.global_position + Vector2(0, -28), delta * 12.0)
				else:
					pos = origin + Vector2(sin(float(creature.phase) * 0.25) * 8.0, 0.0)
			"moth":
				pos = origin + Vector2(cos(float(creature.phase) * 0.65) * 28.0, sin(float(creature.phase) * 1.15) * 16.0)
				if room_index == int(creature.room) and pos.distance_to(player.global_position) < 62.0:
					pos += (pos - player.global_position).normalized() * delta * 20.0
			"watcher":
				pos = origin + Vector2(sin(float(creature.phase) * 0.3) * 4.0, sin(float(creature.phase) * 0.8) * 2.0)
				if room_index == int(creature.room) and pos.distance_to(player.global_position) < 105.0:
					pos += (pos - player.global_position).normalized() * delta * 8.0
		var previous_position: Vector2 = creature.get("previous_position", pos)
		var travel_distance := previous_position.distance_to(pos)
		creature.previous_position = pos
		creature.reaction_time = maxf(0.0, float(creature.get("reaction_time", 0.0)) - delta)
		var trust_level := inventory_manager.relationship_level(str(creature.id))
		var is_bonded := trust_level >= 2 or inventory_manager.has_quest_flag("bond_" + str(creature.id))
		var is_friendly := trust_level >= 1 or is_bonded
		if room_index == int(creature.room) and is_friendly:
			pos = pos.move_toward(player.global_position + Vector2(0, -24), delta * (9.0 if is_bonded else 3.5))
		creature.position = pos
		var animation_rate := 12.0 if companion_combo_time > 0.0 else (8.5 if is_friendly else 5.0)
		creature.anim_frame = int(floor(float(creature.phase) * animation_rate)) % 4
		var near_player := room_index == int(creature.room) and pos.distance_to(player.global_position) < 68.0
		if near_player and is_friendly:
			creature.reaction_time = 0.32
		creature.anim_state = "attack" if companion_combo_time > 0.0 and is_bonded else ("move" if travel_distance > 1.8 else ("react" if float(creature.reaction_time) > 0.0 else "idle"))
		creature.mood = "companion" if is_bonded else ("friendly" if is_friendly else ("curious" if room_index == int(creature.room) and pos.distance_to(player.global_position) < 82.0 else "idle"))
		if room_index == int(creature.room) and pos.distance_to(player.global_position) < 56.0 and not bool(creature.get("discovered", false)):
			creature.discovered = true
			inventory_manager.record_event("creature_" + str(creature.id), "Field note recorded: " + str(creature.name) + ".")
			var observed := 0
			for flag in inventory_manager.quest_flags:
				if str(flag).begins_with("creature_"):
					observed += 1
			if observed >= 3:
				inventory_manager.record_event("field_study_complete", "Three different presences have been documented.")
	queue_redraw()

func _draw_creatures() -> void:
	for creature in creatures:
		if int(creature.room) != room_index:
			continue
		var p: Vector2 = creature.position
		var frame := int(creature.get("anim_frame", 0))
		var bob := sin(float(creature.phase) * 3.2) * 2.0
		var blink := fposmod(float(creature.phase), 4.8) > 4.62
		var companion := str(creature.get("mood", "idle")) == "companion"
		draw_rect(Rect2(p.x - 8, p.y + 8, 16, 2), Color(0.04, 0.03, 0.06, 0.40))
		match str(creature.kind):
			"wisp":
				_draw_companion_sprite("candle_wisp", p + Vector2(0, bob), frame)
			"moth":
				_draw_companion_sprite("hush_moth", p + Vector2(0, bob), frame)
			"rootling":
				_draw_companion_sprite("rootling", p + Vector2(0, bob), frame)
			"listener":
				_draw_companion_sprite("stone_listener", p + Vector2(0, bob), frame)
			"watcher":
				_draw_companion_sprite("veil_watcher", p + Vector2(0, bob), frame)
		if companion:
			draw_arc(p + Vector2(0, -2), 16.0, 0.0, TAU, 18, Color(0.73, 0.84, 0.63, 0.65), 1.0)
			_draw_companion_animation(creature, p, frame)
			if companion_combo_time > 0.0 and _companion_combo_should_draw(str(creature.id)):
				_draw_companion_combo_attack(creature, p, frame)
		if creature_reveal_time > 0.0:
			draw_arc(p, 17.0, 0.0, TAU, 20, Color("#a8d6e5"), 1.0)
			draw_string(ThemeDB.fallback_font, p + Vector2(-30, -21), str(creature.name), HORIZONTAL_ALIGNMENT_LEFT, 90.0, 8, Color("#d7e6ec"))

func _build_companion_textures() -> void:
	companion_textures.clear()
	companion_animation_frames.clear()
	companion_animation_atlas = null
	var atlas_path := "res://assets/sprites/deadonion_companion_atlas.svg"
	if ResourceLoader.exists(atlas_path):
		companion_animation_atlas = load(atlas_path) as Texture2D
	var companion_ids := ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]
	for index in range(companion_ids.size()):
		if companion_animation_atlas != null:
			var frames: Array[Texture2D] = []
			for state_index in range(4):
				var atlas_texture := AtlasTexture.new()
				atlas_texture.atlas = companion_animation_atlas
				atlas_texture.region = Rect2(state_index * 32, index * 32, 32, 32)
				frames.append(atlas_texture)
			companion_animation_frames[companion_ids[index]] = frames
		var fallback := AtlasTexture.new()
		fallback.atlas = CHARACTER_ATLAS
		fallback.region = Rect2(index * 32, 160, 32, 40)
		companion_textures[companion_ids[index]] = fallback

func _draw_companion_sprite(companion_id: String, center: Vector2, frame: int) -> void:
	var texture: Texture2D = companion_textures.get(companion_id)
	var frames: Array = companion_animation_frames.get(companion_id, [])
	var animation_frame := int(posmod(frame, 4))
	if not frames.is_empty():
		texture = frames[animation_frame]
	if texture == null:
		return
	var sprite_size := Vector2(34, 40)
	var pose := float(frame % 4)
	var bob := sin(ambient_clock * 2.8 + pose * 0.8)
	var rotation := 0.0
	match companion_id:
		"candle_wisp":
			sprite_size = Vector2(28, 36) * Vector2(1.0 + sin(ambient_clock * 8.0) * 0.045, 1.0 + cos(ambient_clock * 8.0) * 0.035)
			center.y += bob * 2.8
			rotation = sin(ambient_clock * 5.5) * 0.055
			draw_circle(center + Vector2(0, -5), 13.0 + sin(ambient_clock * 5.0) * 1.8, Color(0.98, 0.67, 0.32, 0.15))
			for ember in range(3):
				var ember_angle := ambient_clock * 1.8 + float(ember) * TAU / 3.0
				var ember_pos := center + Vector2(cos(ember_angle) * (13.0 + float(ember % 2) * 3.0), sin(ember_angle * 1.3) * 11.0)
				draw_rect(Rect2(ember_pos, Vector2(2, 2)), Color("#ffe0a0"))
		"hush_moth":
			sprite_size = Vector2(40, 34) * Vector2(1.0 + sin(ambient_clock * 10.0) * 0.10, 1.0 - sin(ambient_clock * 10.0) * 0.045)
			center.y += sin(ambient_clock * 2.2) * 3.0
			rotation = sin(ambient_clock * 4.0) * 0.09
			draw_circle(center + Vector2(0, -3), 15.0, Color(0.72, 0.62, 0.88, 0.09))
		"rootling":
			sprite_size = Vector2(36, 40) * Vector2(1.0 + sin(ambient_clock * 3.0) * 0.035, 1.0 - absf(sin(ambient_clock * 3.0)) * 0.025)
			center.y += absf(bob) * 1.2
			rotation = sin(ambient_clock * 1.7) * 0.035
		"stone_listener":
			sprite_size = Vector2(40, 42) * Vector2(1.0 + sin(ambient_clock * 1.7) * 0.018, 1.0 + cos(ambient_clock * 1.7) * 0.018)
			center.y += sin(ambient_clock * 1.7) * 1.0
			rotation = sin(ambient_clock * 0.8) * 0.018
			draw_circle(center + Vector2(0, -4), 15.0 + sin(ambient_clock * 2.0) * 1.5, Color(0.48, 0.73, 0.82, 0.10))
		"veil_watcher":
			sprite_size = Vector2(34, 42) * Vector2(1.0 + sin(ambient_clock * 2.5) * 0.025, 1.0 + cos(ambient_clock * 2.5) * 0.035)
			center += Vector2(sin(ambient_clock * 1.1) * 1.8, sin(ambient_clock * 2.0) * 2.2)
			rotation = sin(ambient_clock * 1.4) * 0.045
	draw_set_transform(center, rotation, Vector2.ONE)
	draw_texture_rect(texture, Rect2(-sprite_size * 0.5, sprite_size), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_companion_animation(creature: Dictionary, p: Vector2, frame: int) -> void:
	var pulse := sin(float(creature.phase) * 4.0)
	match str(creature.id):
		"candle_wisp":
			for spark in range(4):
				var angle := float(spark) * TAU / 4.0 + float(creature.phase) * 1.7
				var offset := Vector2(cos(angle) * 15.0, sin(angle) * 9.0)
				draw_rect(Rect2(p + offset, Vector2(2, 2)), Color("#ffe0a0"))
			draw_rect(Rect2(p.x - 2, p.y + 11 + float(frame % 2), 4, 2), Color("#d98d62"))
		"hush_moth":
			var wing := 7.0 + float(frame % 2) * 4.0
			draw_line(p + Vector2(-3, -1), p + Vector2(-wing - 5, -wing * 0.45), Color("#c8b8dc"), 2.0)
			draw_line(p + Vector2(3, -1), p + Vector2(wing + 5, -wing * 0.45), Color("#c8b8dc"), 2.0)
			draw_rect(Rect2(p.x - 1, p.y + 12, 2, 4), Color("#b9a3cf"))
		"rootling":
			for root_index in range(3):
				var root_x := p.x - 8.0 + float(root_index) * 8.0
				var root_sway := sin(float(creature.phase) * 2.0 + float(root_index)) * 5.0
				draw_line(Vector2(root_x, p.y + 8), Vector2(root_x + root_sway, p.y + 16), Color("#8ca879"), 2.0)
			draw_rect(Rect2(p.x - 3, p.y - 14 - pulse * 2.0, 6, 2), Color("#c3d49a"))
		"stone_listener":
			for ring in range(2):
				var radius := 17.0 + float(ring) * 5.0 + fposmod(float(creature.phase) * 8.0, 5.0)
				draw_arc(p + Vector2(0, -4), radius, 3.7, 5.7, 12, Color(0.72, 0.68, 0.84, 0.45), 1.0)
			draw_rect(Rect2(p.x - 11, p.y + 10, 22, 2), Color("#9c91ac"))
		"veil_watcher":
			var echo_shift := 5.0 + pulse * 2.0
			draw_rect(Rect2(p.x - 13 - echo_shift, p.y - 2, 3, 12), Color(0.57, 0.47, 0.68, 0.55))
			draw_rect(Rect2(p.x + 10 + echo_shift, p.y - 2, 3, 12), Color(0.57, 0.47, 0.68, 0.55))
			draw_line(p + Vector2(-8, 13), p + Vector2(0, 18 + pulse * 2.0), Color("#a18bad"), 1.0)
	if inventory_manager.new_game_plus_cycle() > 0:
		var glow := Color("#e5c58e") if inventory_manager.has_quest_flag("ngplus_companion_" + str(creature.id)) else Color("#9c83b6")
		match str(creature.id):
			"candle_wisp":
				draw_rect(Rect2(p.x - 2, p.y - 19 - float(frame % 2) * 2.0, 4, 5), glow)
				draw_rect(Rect2(p.x - 5, p.y - 16, 2, 2), Color("#fff0c9"))
			"hush_moth":
				var wing_span := 12 + frame % 3 * 3
				draw_rect(Rect2(p.x - float(wing_span), p.y - 5, 4, 3), glow)
				draw_rect(Rect2(p.x + float(wing_span) - 4, p.y - 5, 4, 3), glow)
			"rootling":
				for root_frame in range(3):
					draw_rect(Rect2(p.x - 9 + root_frame * 8, p.y + 15 + float((frame + root_frame) % 2) * 2.0, 3, 5), glow)
			"stone_listener":
				draw_rect(Rect2(p.x - 15 - float(frame % 2) * 2.0, p.y - 7, 3, 3), glow)
				draw_rect(Rect2(p.x + 12 + float(frame % 2) * 2.0, p.y - 7, 3, 3), glow)
			"veil_watcher":
				draw_rect(Rect2(p.x - 16, p.y - 8 - float(frame % 2) * 2.0, 3, 14), glow)
				draw_rect(Rect2(p.x + 13, p.y - 8 + float(frame % 2) * 2.0, 3, 14), glow)

func _companion_combo_should_draw(creature_id: String) -> bool:
	var participant_index := companion_combo_participants.find(creature_id)
	if participant_index < 0:
		return false
	if companion_combo_stage == "chain":
		return participant_index == companion_combo_stage_index
	if companion_combo_stage == "finisher":
		return participant_index == companion_combo_stage_index
	return false

func _draw_companion_combo_attack(creature: Dictionary, p: Vector2, frame: int) -> void:
	var phase := concordance_animation_time * 8.0 + float(frame) * 0.7
	var strength := clampf(companion_combo_time / 2.0, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(phase)
	var is_finisher := companion_combo_stage == "finisher"
	var burst := 1.0 + pulse * (1.7 if is_finisher else 0.65)
	match str(creature.id):
		"candle_wisp":
			var flame_radius := (11.0 if is_finisher else 7.0) * burst
			draw_circle(p + Vector2(0, -8), flame_radius, Color(1.0, 0.48, 0.18, 0.20 * strength))
			for spark in range(8 if is_finisher else 4):
				var angle := phase + float(spark) * TAU / float(8 if is_finisher else 4)
				var reach := flame_radius + (19.0 if is_finisher else 8.0)
				var spark_point := p + Vector2(cos(angle), sin(angle)) * reach
				draw_rect(Rect2(spark_point, Vector2(3, 3) if is_finisher else Vector2(2, 2)), Color("#ffe0a0"))
			if is_finisher:
				draw_arc(p, 28.0 + pulse * 12.0, phase, phase + PI * 1.65, 32, Color(1.0, 0.67, 0.30, 0.85), 3.0)
		"hush_moth":
			var wing_span := (18.0 if is_finisher else 10.0) * burst
			var wing_color := Color(0.88, 0.78, 1.0, 0.95 * strength)
			draw_line(p + Vector2(-2, -3), p + Vector2(-wing_span, -wing_span * 0.65), wing_color, 3.0 if is_finisher else 2.0)
			draw_line(p + Vector2(2, -3), p + Vector2(wing_span, -wing_span * 0.65), wing_color, 3.0 if is_finisher else 2.0)
			for mote in range(7 if is_finisher else 3):
				var mote_angle := phase + float(mote) * TAU / float(7 if is_finisher else 3)
				var mote_pos := p + Vector2(cos(mote_angle) * wing_span * 1.45, sin(mote_angle) * wing_span * 0.8)
				draw_rect(Rect2(mote_pos, Vector2(3, 3) if is_finisher else Vector2(2, 2)), Color("#e6d7ff"))
			if is_finisher:
				draw_arc(p, 32.0, phase, phase + PI, 28, Color(0.82, 0.72, 0.98, 0.78), 2.0)
		"rootling":
			for root_index in range(7 if is_finisher else 4):
				var angle := -PI * 0.9 + float(root_index) * PI * (0.3 if is_finisher else 0.6)
				var reach := (34.0 if is_finisher else 21.0) * burst
				var tip := p + Vector2(cos(angle + sin(phase) * 0.08), sin(angle)) * reach
				draw_line(p + Vector2(0, 8), tip, Color(0.58, 0.82, 0.48, strength), 3.0 if is_finisher else 2.0)
				draw_rect(Rect2(tip - Vector2(2, 2), Vector2(4, 4) if is_finisher else Vector2(3, 3)), Color("#d5e8a9"))
			if is_finisher:
				draw_arc(p + Vector2(0, 8), 27.0 + pulse * 8.0, PI, TAU, 28, Color("#a5c987"), 3.0)
		"stone_listener":
			for ring in range(5 if is_finisher else 2):
				var radius := 17.0 + float(ring) * (9.0 if is_finisher else 5.0) + fposmod(phase * 2.0 + float(ring) * 4.0, 8.0)
				draw_arc(p + Vector2(0, -4), radius, phase * 0.15, phase * 0.15 + PI * (1.8 if is_finisher else 1.2), 24, Color(0.66, 0.84, 0.96, 0.78 * strength), 3.0 if is_finisher else 2.0)
			if is_finisher:
				draw_circle(p, 5.0 + pulse * 4.0, Color(0.75, 0.9, 1.0, 0.35))
		"veil_watcher":
			var echo_offset := (19.0 if is_finisher else 9.0) * burst
			var echo_alpha := 0.35 + 0.55 * strength
			for echo_index in range(3 if is_finisher else 2):
				var echo_shift := float(echo_index) * 4.0
				draw_rect(Rect2(p + Vector2(-echo_offset - 4.0 - echo_shift, -12), Vector2(3, 24)), Color(0.72, 0.62, 0.92, echo_alpha / float(echo_index + 1)))
				draw_rect(Rect2(p + Vector2(echo_offset + 1.0 + echo_shift, -12), Vector2(3, 24)), Color(0.72, 0.62, 0.92, echo_alpha / float(echo_index + 1)))
			draw_line(p + Vector2(-7, 0), p + Vector2(7, 0), Color("#f0e2ff"), 3.0 if is_finisher else 2.0)
			if is_finisher:
				draw_arc(p, 31.0 + pulse * 8.0, phase, phase + PI * 1.7, 32, Color(0.82, 0.72, 0.98, 0.8), 3.0)

func _draw_companion_concordance_effect() -> void:
	if not is_instance_valid(player):
		return
	var center := player.global_position
	var strength := clampf(companion_combo_time / 5.0, 0.0, 1.0)
	var radius := 25.0 + sin(concordance_animation_time * 5.0) * 4.0
	var ring_color := Color("#f0d59a") if companion_combo_kind == "fivefold_chorus" else Color("#bba5d7")
	var finisher_flash := 0.0
	if companion_combo_stage == "finisher":
		finisher_flash = 0.35 + 0.35 * (0.5 + 0.5 * sin(concordance_animation_time * 16.0))
	draw_arc(center, radius + finisher_flash * 16.0, 0.0, TAU, 36, Color(ring_color.r, ring_color.g, ring_color.b, (0.45 + finisher_flash) * strength), 2.0 if companion_combo_stage != "finisher" else 4.0)
	for creature in creatures:
		if int(creature.room) != room_index:
			continue
		var creature_id := str(creature.id)
		if inventory_manager.relationship_level(creature_id) < 2 and not inventory_manager.has_quest_flag("bond_" + creature_id):
			continue
		var origin: Vector2 = creature.position
		var pulse_point := center.lerp(origin, 0.35 + sin(concordance_animation_time * 7.0) * 0.08)
		draw_line(origin, pulse_point, Color(ring_color.r, ring_color.g, ring_color.b, 0.62 * strength), 2.0)
		draw_rect(Rect2(pulse_point - Vector2(2, 2), Vector2(4, 4)), Color("#fff0cf"))
	for ray in range(companion_combo_count):
		var angle := concordance_animation_time * 1.8 + float(ray) * TAU / float(maxi(1, companion_combo_count))
		var start := center + Vector2(cos(angle), sin(angle)) * 13.0
		var finish := center + Vector2(cos(angle), sin(angle)) * (radius + 10.0)
		draw_line(start, finish, Color(ring_color.r, ring_color.g, ring_color.b, 0.72 * strength), 2.0)
		draw_rect(Rect2(finish - Vector2(2, 2), Vector2(4, 4)), Color("#fff0cf"))

func _draw_ambient() -> void:
	if room_index == 9:
		for i in range(18):
			var mote_x := fposmod(float(i * 37) + ambient_clock * (2.0 + float(i % 3)), 620.0) + 10.0
			var mote_y := 80.0 + fposmod(float(i * 29) + ambient_clock * 3.0, 240.0)
			draw_rect(Rect2(mote_x, mote_y, 2, 2), Color("#e8d6a8") if i % 2 == 0 else Color("#b7c1cf"))
	elif room_index == 8:
		for i in range(10):
			var mote_angle := ambient_clock * 0.16 + float(i) * TAU / 10.0
			var mote := Vector2(320, 175) + Vector2(cos(mote_angle), sin(mote_angle)) * (110.0 + sin(ambient_clock + float(i)) * 8.0)
			draw_rect(Rect2(mote, Vector2(3, 3)), Color("#c5b4d7"))
	elif room_index == 7:
		for i in range(22):
			var drift_x := fposmod(float(i * 29) + ambient_clock * (4.0 + float(i % 4)), 620.0) + 10.0
			var drift_y := 78.0 + fposmod(float(i * 41) + ambient_clock * (7.0 + float(i % 3)), 250.0)
			draw_rect(Rect2(drift_x, drift_y, 2, 2), Color("#e2d5b4") if i % 3 == 0 else Color("#aebdd0"))
		for i in range(5):
			var ray_x := 100.0 + float(i) * 110.0
			draw_line(Vector2(ray_x, 50), Vector2(ray_x + sin(ambient_clock * 0.25 + float(i)) * 14.0, 150), Color(0.82, 0.79, 0.68, 0.12), 2.0)
	elif room_index == 6:
		for i in range(12):
			var star_angle := ambient_clock * 0.12 + float(i) * TAU / 12.0
			var star_x := 320.0 + cos(star_angle) * (95.0 + sin(ambient_clock * 0.6 + float(i)) * 9.0)
			var star_y := 178.0 + sin(star_angle) * (48.0 + cos(ambient_clock * 0.4 + float(i)) * 5.0)
			draw_rect(Rect2(star_x, star_y, 2, 2), Color("#c9bde8"))
		for i in range(5):
			var orbit := ambient_clock * 0.22 + float(i) * TAU / 5.0
			draw_arc(Vector2(320, 178), 74.0 + float(i) * 7.0, orbit, orbit + 0.7, 12, Color(0.65, 0.58, 0.82, 0.24), 1.0)
	elif room_index == 0:
		for i in range(7):
			var ember_x := fposmod(float(i * 83) + ambient_clock * (7.0 + float(i % 3)), 600.0) + 20.0
			var ember_y := 250.0 - fposmod(ambient_clock * (9.0 + float(i % 2)) + float(i * 31), 170.0)
			draw_rect(Rect2(ember_x, ember_y, 2, 2), Color(0.91, 0.58, 0.34, 0.45))
	elif room_index == 1:
		for i in range(5):
			var root_x := 70.0 + float(i) * 124.0
			var sway := sin(ambient_clock * 1.2 + float(i)) * 5.0
			draw_line(Vector2(root_x, 48), Vector2(root_x + sway, 76), Color("#64734f"), 2.0)
			draw_rect(Rect2(root_x + sway - 2, 72, 4, 3), Color("#849267"))
	elif room_index == 2:
		for i in range(4):
			var dust_point := Vector2(120.0 + float(i) * 130.0, 145.0 + sin(ambient_clock * 0.7 + float(i)) * 28.0)
			draw_arc(dust_point, 7.0 + fposmod(ambient_clock * 4.0 + float(i) * 3.0, 8.0), 0.0, TAU, 12, Color(0.72, 0.61, 0.82, 0.22), 1.0)
	elif room_index == 3:
		for i in range(3):
			var bell_point := Vector2(200.0 + float(i) * 120.0, 210.0)
			var pulse := fposmod(ambient_clock * 0.55 + float(i) * 0.33, 1.0)
			draw_arc(bell_point, 12.0 + pulse * 20.0, 0.0, TAU, 16, Color(0.72, 0.57, 0.85, 0.24 * (1.0 - pulse)), 1.0)
	elif room_index == 4:
		for i in range(18):
			var rain_x := fposmod(float(i * 37) + ambient_clock * 28.0, 620.0) + 10.0
			var rain_y := fposmod(float(i * 53) + ambient_clock * (75.0 + float(i % 4) * 8.0), 290.0) + 52.0
			draw_line(Vector2(rain_x, rain_y), Vector2(rain_x - 2, rain_y + 6), Color(0.42, 0.72, 0.78, 0.28), 1.0)
		for i in range(3):
			var ripple := fposmod(ambient_clock * 18.0 + float(i) * 42.0, 42.0)
			draw_arc(Vector2(150.0 + float(i) * 170.0, 326.0), ripple, 0.0, TAU, 18, Color(0.48, 0.72, 0.78, 0.22), 1.0)
	elif room_index == 5:
		for i in range(10):
			var petal_angle := ambient_clock * (0.18 + float(i % 3) * 0.04) + float(i) * TAU / 10.0
			var petal_x := 320.0 + cos(petal_angle) * (54.0 + sin(ambient_clock + float(i)) * 7.0)
			var petal_y := 180.0 + sin(petal_angle) * (32.0 + cos(ambient_clock * 0.8 + float(i)) * 6.0)
			draw_rect(Rect2(petal_x, petal_y, 2, 3), Color("#b8d39e"))
		for i in range(4):
			var vine_x := 88.0 + float(i) * 150.0
			var vine_sway := sin(ambient_clock * 0.8 + float(i)) * 7.0
			draw_line(Vector2(vine_x, 48), Vector2(vine_x + vine_sway, 78), Color("#66845d"), 2.0)
	if room_index == 5:
		for i in range(10):
			var speck_x := fposmod(float(i * 61) + sin(ambient_clock + float(i)) * 18.0, 620.0) + 10.0
			var speck_y := 90.0 + fposmod(float(i * 29) + ambient_clock * 3.0, 220.0)
			draw_rect(Rect2(speck_x, speck_y, 2, 2), Color("#b8d39e"))
	for point in [Vector2(88, 154), Vector2(536, 166)]:
		var flicker := 1.0 + sin(ambient_clock * 8.0 + point.x) * 0.18
		var glow := 4.0 * flicker
		draw_circle(point + Vector2(0, -3), glow, Color(0.92, 0.54, 0.31, 0.10))
		draw_rect(Rect2(point.x - 1, point.y - 6 - sin(ambient_clock * 11.0) * 2.0, 2, 3), Color("#ffe0a0"))
	for index in range(8):
		var x := fposmod(float(index * 79) + ambient_clock * (5.0 + float(index % 3)), 620.0) + 10.0
		var y := 105.0 + float((index * 37) % 210) + sin(ambient_clock + float(index)) * 3.0
		draw_rect(Rect2(x, y, 1, 1), Color(0.78, 0.67, 0.85, 0.45))
	if rune_reveal_time > 0.0:
		for point in [Vector2(128, 218), Vector2(512, 226), Vector2(320, 220)]:
			draw_arc(point, 10.0 + sin(ambient_clock * 5.0) * 2.0, 0.0, TAU, 20, Color("#d4a7ec"), 2.0)


func _draw_rare_reward_cinematic() -> void:
	if rare_reward_cinematic_time <= 0.0:
		return
	var progress := 1.0 - rare_reward_cinematic_time / 2.4
	var alpha := minf(minf(1.0, progress * 5.0), rare_reward_cinematic_time * 2.0)
	var center := Vector2(320, 190)
	draw_circle(center, 20.0 + progress * 42.0, Color(0.88,0.72,1.0,0.08*alpha))
	draw_arc(center, 16.0 + progress * 40.0, 0.0, TAU, 40, Color(0.92,0.78,1.0,alpha), 2.0)
	for shard in range(8):
		var angle := TAU * float(shard) / 8.0 + ambient_clock
		var point := center + Vector2(cos(angle),sin(angle)) * (30.0 + progress * 18.0)
		draw_rect(Rect2(point.x-2,point.y-2,4,4),Color("#f5dfb2"))
	draw_string(ThemeDB.fallback_font, Vector2(210,260), "RARE RELIC  ·  " + rare_reward_cinematic_name.to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 220, 10, Color(0.95,0.86,1.0,alpha))

func _process_pending_rare_rewards() -> void:
	var pending: Array = inventory_manager.puzzle_states.get("pending_rare_rewards", [])
	if pending.is_empty() or inventory_manager.items.size() >= InventoryScript.MAX_SLOTS:
		return
	var item_id := str(pending[0])
	if inventory_manager.has_item(item_id):
		pending.pop_front()
	elif inventory_manager.add_item(item_id):
		pending.pop_front()
		rare_reward_cinematic_name = inventory_manager.item_name(item_id)
		rare_reward_cinematic_time = 2.4
		message_label.text = "RECOVERED FROM THE JOURNAL · " + rare_reward_cinematic_name.to_upper()
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "rare_relic")
	inventory_manager.puzzle_states["pending_rare_rewards"] = pending
	inventory_manager.save_game()

func _draw_guardian_intro() -> void:
	if guardian_intro_time <= 0.0 or room_index != 13 or inventory_manager.has_quest_flag("ngplus_boss_complete"):
		return
	var progress := 1.0 - guardian_intro_time / 3.2
	var alpha := minf(0.82, guardian_intro_time * 0.42)
	draw_rect(Rect2(0, 48, 640, 312), Color(0.025, 0.015, 0.045, alpha))
	var tremor := sin(ambient_clock * 19.0) * progress * 3.0
	for ray in range(7):
		var x := 80.0 + float(ray) * 80.0
		draw_line(Vector2(x, 58), Vector2(320.0 + tremor, 150.0), Color(0.73, 0.56, 0.88, 0.22 * progress), 1.0)
	draw_string(ThemeDB.fallback_font, Vector2(155, 306), "THE KEEPER OF THE LAST LIGHT", HORIZONTAL_ALIGNMENT_CENTER, 330, 13, Color(0.94, 0.83, 1.0, alpha))

func _draw_guardian_ascension_cinematic() -> void:
	if guardian_ascension_cinematic_time <= 0.0 or room_index != 13:
		return
	var progress := 1.0 - guardian_ascension_cinematic_time / 7.5
	var fade := sin(progress * PI)
	draw_rect(Rect2(0,48,640,312),Color(0.025,0.018,0.05,0.58*fade))
	for ray in range(12):
		var angle := TAU * float(ray) / 12.0 + progress * 0.18
		var end := Vector2(320,135) + Vector2(cos(angle),sin(angle)) * (40.0 + progress*250.0)
		draw_line(Vector2(320,135),end,Color(0.88,0.76,1.0,0.24*fade),1.0)
	var title := "THE LAST LIGHT REMAINS" if progress > 0.55 else ("THE OLD FORM FALLS AWAY" if progress > 0.2 else "THE AFTERGLOW AWAKENS")
	draw_string(ThemeDB.fallback_font,Vector2(120,318),title,HORIZONTAL_ALIGNMENT_CENTER,400,15,Color(0.96,0.88,1.0,fade))

func _draw_pickups() -> void:
	for pickup in PICKUPS:
		if int(pickup.room) != room_index or inventory_manager.has_item(str(pickup.id)):
			continue
		var required_flag := str(pickup.get("requires", ""))
		if not required_flag.is_empty() and not inventory_manager.has_quest_flag(required_flag):
			continue
		if bool(pickup.get("requires_bloom", false)) and not inventory_manager.has_quest_flag("silent_bloom_found"):
			continue
		var point: Vector2 = pickup.position
		_draw_interactive_sprite(4, point, Vector2(24, 28), true, float(room_index) * 0.37 + float(PICKUPS.find(pickup)))

func _draw_puzzles() -> void:
	if room_index == 9:
		if inventory_manager.has_quest_flag("rootbound_ending_complete"):
			_draw_interactive_sprite(4, Vector2(320, 220), Vector2(52, 52), true, 0.2)
	elif room_index == 7:
		var final_progress := int(inventory_manager.puzzle_states.get("rootbound_final_chord", 0))
		for i in range(3):
			var memory_point := Vector2(200 + i * 120, 175)
			var lit := inventory_manager.has_quest_flag("rootbound_final_chord") or i < final_progress
			_draw_interactive_sprite(4, memory_point, Vector2(30, 42), lit, float(i))
		if inventory_manager.has_quest_flag("rootbound_final_chord"):
			_draw_interactive_sprite(3, Vector2(320, 260), Vector2(46, 46), true, 1.0)
	elif room_index == 6:
		var observatory_progress := int(inventory_manager.puzzle_states.get("root_observatory_echo", 0))
		for i in range(3):
			var point := Vector2(200 + i * 120, 210)
			var active := inventory_manager.has_quest_flag("root_observatory_resonance") or i < observatory_progress
			_draw_interactive_sprite(0, point, Vector2(36, 48), active, float(i) * 0.7)
		if inventory_manager.has_quest_flag("root_observatory_resonance"):
			_draw_interactive_sprite(3, Vector2(320, 280), Vector2(48, 48), true, 0.8)
		if inventory_manager.has_quest_flag("root_observatory_concordance"):
			_draw_interactive_sprite(5, Vector2(590, 296), Vector2(56, 48), true, 1.2)
	elif room_index == 3:
		for i in range(3):
			var point := Vector2(200 + i * 120, 210)
			var active := inventory_manager.has_quest_flag("gallery_puzzle_solved") or i < gallery_progress
			_draw_interactive_sprite(0, point, Vector2(30, 42), active, float(i))
		if inventory_manager.has_quest_flag("gallery_puzzle_solved"):
			_draw_interactive_sprite(5, Vector2(592, 297), Vector2(52, 42), true, 0.5)
	elif room_index == 4:
		for i in range(3):
			var point := Vector2(200 + i * 120, 190)
			var active := inventory_manager.has_quest_flag("archive_puzzle_solved") or i < archive_progress
			_draw_interactive_sprite(2, point, Vector2(34, 48), active, float(i) * 0.6)
		if inventory_manager.has_quest_flag("archive_puzzle_solved"):
			_draw_interactive_sprite(5, Vector2(592, 297), Vector2(52, 42), true, 0.4)
			if inventory_manager.has_quest_flag("secret_path_revealed"):
				_draw_interactive_sprite(5, Vector2(592, 282), Vector2(28, 36), true, 1.4)
func _draw_chests() -> void:
	var chests := [
		{"id": "sanctum_cache", "room": 0, "position": Vector2(500, 145)},
		{"id": "root_cache", "room": 1, "position": Vector2(120, 270)},
		{"id": "reliquary_cache", "room": 2, "position": Vector2(470, 210)}
	]
	for chest in chests:
		if int(chest.room) != room_index:
			continue
		var point: Vector2 = chest.position
		var opened := inventory_manager.has_opened_chest(str(chest.id))
		if treasure_reveal_time > 0.0 and not opened:
			_draw_pixel_light(point, Color("#e6bd83"), 0.48 + 0.12 * sin(ambient_clock * 5.0), 26.0)
		_draw_interactive_sprite(3, point, Vector2(38, 34), not opened, float(room_index))

func _draw_silent_conservatory() -> void:
	_draw_pixel_light(Vector2(320, 180), Color("#b6d59a"), 0.75 + 0.15 * sin(ambient_clock * 2.0), 42.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(296, 156, 48, 48), Rect2(0, 5 * 32, 32, 32))
	if inventory_manager.has_quest_flag("silent_bloom_found"):
		draw_circle(Vector2(320, 180), 22.0 + sin(ambient_clock * 2.0) * 2.0, Color(0.68, 0.83, 0.58, 0.10))
	if inventory_manager.has_quest_flag("conservatory_secret_open"):
		_draw_pixel_light(Vector2(554, 182), Color("#a9c77b"), 0.82, 36.0)
		draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(520, 144, 64, 64), Rect2(32, 5 * 32, 32, 32))
		draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(536, 174, 40, 40), Rect2((2 + posmod(int(ambient_clock * 3.0), 2)) * 32, 5 * 32, 32, 32))
		draw_string(ThemeDB.fallback_font, Vector2(505, 232), "ROOT HOLLOW", HORIZONTAL_ALIGNMENT_CENTER, 90.0, 8, Color("#c1d6ad"))
	else:
		draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(532, 154, 32, 32), Rect2(2 * 32, 5 * 32, 32, 32))
	if inventory_manager.has_quest_flag("conservatory_secret_open"):
		var trial := int(inventory_manager.puzzle_states.get("root_hollow_chorus", 0))
		draw_rect(Rect2(474, 250, 22, 22), Color("#263d30"))
		draw_rect(Rect2(480, 256, 10, 10), Color("#8ca879") if trial >= 1 else Color("#52614b"))
		draw_rect(Rect2(544, 250, 22, 22), Color("#30263d"))
		draw_rect(Rect2(550, 256, 10, 10), Color("#c8b8dc") if trial >= 2 else Color("#665975"))
		draw_string(ThemeDB.fallback_font, Vector2(466, 290), "ROOT WARD", HORIZONTAL_ALIGNMENT_LEFT, 70.0, 7, Color("#a9c99a"))
		draw_string(ThemeDB.fallback_font, Vector2(535, 290), "ECHO CHIME", HORIZONTAL_ALIGNMENT_LEFT, 70.0, 7, Color("#c8b8dc"))
		if trial >= 2:
			for i in range(5):
				var chorus_angle := ambient_clock * 0.7 + float(i) * TAU / 5.0
				draw_rect(Rect2(520 + cos(chorus_angle) * 30.0, 242 + sin(chorus_angle) * 8.0, 2, 2), Color("#e4d7a7"))
		if inventory_manager.has_quest_flag("root_hollow_chorus_solved"):
			var glass_progress := int(inventory_manager.puzzle_states.get("root_hollow_glass", 0))
			for i in range(3):
				var leaf_x := 472.0 + float(i) * 40.0
				var leaf_color := Color("#d9e9c5") if inventory_manager.has_quest_flag("root_hollow_memory_solved") or i < glass_progress else Color("#687c67")
				var leaf_sway := sin(ambient_clock * 1.4 + float(i)) * 2.0
				draw_line(Vector2(leaf_x, 128), Vector2(leaf_x + leaf_sway, 110), leaf_color, 2.0)
				draw_rect(Rect2(leaf_x - 2, 107, 5, 4), leaf_color)
			if inventory_manager.has_quest_flag("root_hollow_memory_solved"):
				draw_circle(Vector2(520, 120), 26.0 + sin(ambient_clock * 2.0) * 3.0, Color(0.76, 0.86, 0.72, 0.12))
		if inventory_manager.has_quest_flag("root_hollow_memory_solved"):
			var concord_progress := int(inventory_manager.puzzle_states.get("root_hollow_fivefold", 0))
			for i in range(3):
				var sigil_x := 480.0 + float(i) * 40.0
				var sigil_color := Color("#e6d9a5") if inventory_manager.has_quest_flag("root_hollow_fivefold_solved") or i < concord_progress else Color("#596b59")
				var sigil_bob := sin(ambient_clock * 1.6 + float(i)) * 2.0
				draw_rect(Rect2(sigil_x - 4, 169 + sigil_bob, 8, 12), sigil_color)
				draw_rect(Rect2(sigil_x - 2, 172 + sigil_bob, 4, 6), Color("#27382e"))
			if inventory_manager.has_quest_flag("root_hollow_fivefold_solved"):
				draw_circle(Vector2(520, 175), 30.0 + sin(ambient_clock * 2.2) * 4.0, Color(0.82, 0.78, 0.58, 0.12))
				draw_string(ThemeDB.fallback_font, Vector2(480, 198), "FIVEFOLD", HORIZONTAL_ALIGNMENT_CENTER, 80.0, 7, Color("#e4d7a7"))
	draw_string(ThemeDB.fallback_font, Vector2(275, 218), "THE SILENT BLOOM", HORIZONTAL_ALIGNMENT_CENTER, 90.0, 8, Color("#c1d6ad"))


func _draw_root_observatory() -> void:
	_draw_pixel_light(Vector2(320, 280), Color("#b5a8e8"), 0.74 + 0.18 * sin(ambient_clock * 1.4), 48.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(288, 248, 64, 64), Rect2(0, 6 * 32, 32, 32))
	draw_string(ThemeDB.fallback_font, Vector2(275, 326), "STARROOT LENS", HORIZONTAL_ALIGNMENT_CENTER, 90.0, 8, Color("#d5c7ec"))

func _draw_observatory_companion_echoes() -> void:
	var companion_ids := ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]
	var echo_points := [Vector2(142, 112), Vector2(498, 112), Vector2(142, 250), Vector2(498, 250), Vector2(320, 88)]
	for i in range(companion_ids.size()):
		if inventory_manager.relationship_level(companion_ids[i]) < 2:
			continue
		var p: Vector2 = echo_points[i]
		var pulse := sin(ambient_clock * 2.0 + float(i))
		draw_circle(p, 12.0 + pulse * 2.0, Color(0.72, 0.72, 0.9, 0.10))
		match companion_ids[i]:
			"candle_wisp":
				for spark in range(4):
					var a := ambient_clock * 1.6 + float(spark) * TAU / 4.0
					draw_rect(Rect2(p + Vector2(cos(a) * 8.0, sin(a) * 8.0), Vector2(2, 2)), Color("#ffe0a0"))
				draw_rect(Rect2(p.x - 2, p.y - 5, 4, 10), Color("#e9d8aa"))
			"hush_moth":
				var wing := 5.0 + absf(pulse) * 5.0
				draw_rect(Rect2(p.x - 11, p.y - wing * 0.5, 9, wing), Color("#a998c5"))
				draw_rect(Rect2(p.x + 2, p.y - wing * 0.5, 9, wing), Color("#c0afd9"))
				draw_line(p + Vector2(-3, 0), p + Vector2(3, 0), Color("#f0dfb9"), 2.0)
			"rootling":
				for root_arm in range(3):
					var dx := float(root_arm - 1) * 7.0
					draw_line(p + Vector2(0, 8), p + Vector2(dx, -5.0 - absf(dx)), Color("#8ca878"), 2.0)
			"stone_listener":
				draw_arc(p, 7.0 + fposmod(ambient_clock * 8.0, 8.0), 0.0, TAU, 16, Color("#b6c4df"), 1.0)
				draw_arc(p, 13.0 + fposmod(ambient_clock * 8.0, 8.0), 0.0, TAU, 16, Color(0.65, 0.75, 0.9, 0.35), 1.0)
			"veil_watcher":
				draw_line(p + Vector2(-7, -7), p + Vector2(0, 8), Color("#88789f"), 2.0)
				draw_line(p + Vector2(7, -7), p + Vector2(0, 8), Color("#88789f"), 2.0)
				draw_rect(Rect2(p.x - 2, p.y - 2, 4, 4), Color("#e8d9ad"))
	if inventory_manager.has_quest_flag("root_observatory_concordance"):
		draw_circle(Vector2(320, 280), 42.0 + sin(ambient_clock * 3.0) * 4.0, Color(0.82, 0.77, 0.96, 0.16))
	if concordance_pulse_time > 0.0:
		for i in range(companion_ids.size()):
			if inventory_manager.relationship_level(companion_ids[i]) < 2:
				continue
			var p: Vector2 = echo_points[i]
			var local_phase := concordance_animation_time * 5.0 - float(i) * 0.7
			if local_phase < 0.0:
				continue
			match companion_ids[i]:
				"candle_wisp":
					for spark in range(6):
						var angle := local_phase + float(spark) * TAU / 6.0
						draw_rect(Rect2(p + Vector2(cos(angle) * 15.0, sin(angle) * 15.0), Vector2(3, 3)), Color("#fff0b0"))
				"hush_moth":
					var wing_span := 8.0 + absf(sin(local_phase * 2.0)) * 12.0
					draw_line(p, p + Vector2(-wing_span, -7), Color("#d3b9e5"), 3.0)
					draw_line(p, p + Vector2(wing_span, -7), Color("#d3b9e5"), 3.0)
				"rootling":
					for root_arm in range(5):
						var arm_x := float(root_arm - 2) * 6.0
						draw_line(p, p + Vector2(arm_x, -12.0 - absf(arm_x) + sin(local_phase) * 3.0), Color("#a5c18b"), 2.0)
				"stone_listener":
					var ring := 8.0 + fposmod(local_phase * 7.0, 22.0)
					draw_arc(p, ring, 0.0, TAU, 18, Color(0.75, 0.86, 1.0, 0.8), 2.0)
				"veil_watcher":
					draw_line(p + Vector2(-9, -8), p + Vector2(-4, 10 + sin(local_phase) * 4.0), Color("#d2c3e5"), 3.0)
					draw_line(p + Vector2(9, -8), p + Vector2(4, 10 - sin(local_phase) * 4.0), Color("#d2c3e5"), 3.0)

func _draw_first_dawn_vault() -> void:
	_draw_pixel_light(Vector2(320, 244), Color("#f0d39a"), 0.78 + 0.16 * sin(ambient_clock * 1.5), 46.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(288, 212, 64, 64), Rect2(0, 7 * 32, 32, 32))
	draw_string(ThemeDB.fallback_font, Vector2(250, 316), "THE FIRST DAWN", HORIZONTAL_ALIGNMENT_CENTER, 140.0, 9, Color("#d8d2c2"))

func _draw_hidden_memories() -> void:
	var memory_points: Array[Dictionary] = []
	if room_index == 7:
		memory_points = [{"id": "hidden_memory_wisp", "position": Vector2(130, 125)}, {"id": "hidden_memory_moth", "position": Vector2(510, 125)}]
	elif room_index == 8:
		memory_points = [{"id": "hidden_memory_rootkeeper", "position": Vector2(320, 285)}]
	for memory in memory_points:
		if inventory_manager.has_quest_flag(str(memory.id)):
			continue
		var p: Vector2 = memory.position
		var bob := sin(ambient_clock * 2.2 + p.x * 0.01) * 2.0
		_draw_interactive_sprite(4, p + Vector2(0, bob), Vector2(30, 34), true, p.x * 0.01)
func _draw_finale_companions() -> void:
	var ids := ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]
	var centers := [Vector2(192, 260), Vector2(256, 270), Vector2(320, 264), Vector2(384, 270), Vector2(448, 260)]
	if room_index == 9:
		centers = [Vector2(220, 150), Vector2(270, 112), Vector2(320, 100), Vector2(370, 112), Vector2(420, 150)]
	for i in range(ids.size()):
		var p: Vector2 = centers[i]
		var phase := ambient_clock * (2.0 + float(i) * 0.13) + float(i) * 1.1
		var bob := sin(phase) * 2.0
		draw_rect(Rect2(p.x - 9, p.y + 9 + bob, 18, 2), Color(0.02, 0.02, 0.04, 0.45))
		match ids[i]:
			"candle_wisp":
				draw_rect(Rect2(p.x - 4, p.y - 3 + bob, 8, 10), Color("#779eb4"))
				draw_rect(Rect2(p.x - 3, p.y - 11 + bob + float(int(phase * 3.0) % 2), 6, 9), Color("#f0d79a"))
				draw_rect(Rect2(p.x - 1, p.y - 15 + bob, 3, 4), Color("#fff1c2"))
				for spark in range(3):
					var a := phase + float(spark) * TAU / 3.0
					draw_rect(Rect2(p + Vector2(cos(a) * 12.0, sin(a) * 9.0), Vector2(2, 2)), Color("#f5dca4"))
			"hush_moth":
				var flap := 6.0 + absf(sin(phase * 2.0)) * 8.0
				draw_rect(Rect2(p.x - flap - 3, p.y - 5 + bob, flap, 9), Color("#8c769e"))
				draw_rect(Rect2(p.x + 3, p.y - 5 + bob, flap, 9), Color("#aa94b9"))
				draw_rect(Rect2(p.x - 2, p.y - 4 + bob, 4, 11), Color("#d8c19a"))
			"rootling":
				draw_rect(Rect2(p.x - 7, p.y - 5 + bob, 14, 13), Color("#59694c"))
				for root_arm in range(4):
					var root_x := p.x - 7.0 + float(root_arm) * 5.0
					draw_line(Vector2(root_x, p.y + 5 + bob), Vector2(root_x + sin(phase + float(root_arm)) * 4.0, p.y + 14 + bob), Color("#91a879"), 2.0)
				draw_rect(Rect2(p.x - 4, p.y - 1 + bob, 3, 3), Color("#e8d69d"))
				draw_rect(Rect2(p.x + 2, p.y - 1 + bob, 3, 3), Color("#e8d69d"))
			"stone_listener":
				draw_rect(Rect2(p.x - 7, p.y - 7 + bob, 14, 17), Color("#555064"))
				draw_rect(Rect2(p.x - 5, p.y - 12 + bob, 4, 6), Color("#817990"))
				draw_rect(Rect2(p.x + 1, p.y - 12 + bob, 4, 6), Color("#817990"))
				draw_arc(p + Vector2(0, -2 + bob), 11.0 + fposmod(phase * 3.0, 7.0), PI, TAU, 12, Color("#c5d0e0"), 1.0)
			"veil_watcher":
				draw_rect(Rect2(p.x - 7, p.y - 8 + bob, 14, 17), Color("#675875"))
				draw_rect(Rect2(p.x - 4, p.y - 4 + bob, 3, 3), Color("#eee0b8"))
				draw_rect(Rect2(p.x + 2, p.y - 4 + bob, 3, 3), Color("#eee0b8"))
				var veil := 4.0 + sin(phase) * 3.0
				draw_line(p + Vector2(-8, 3 + bob), p + Vector2(-10 - veil, 14 + bob), Color("#b8a7c9"), 2.0)
				draw_line(p + Vector2(8, 3 + bob), p + Vector2(10 + veil, 14 + bob), Color("#b8a7c9"), 2.0)

func _draw_finale_mage_emote() -> void:
	if not is_instance_valid(player):
		return
	var p: Vector2 = player.global_position + Vector2(0, -22)
	var pulse := 1.0 + sin(ambient_clock * 8.0) * 0.25
	var color := Color("#f1d9a1") if finale_emote_kind == "dawn" else (Color("#b9d1e5") if finale_emote_kind == "release" else Color("#d7b9ed"))
	for i in range(8):
		var angle := ambient_clock * 1.8 + float(i) * TAU / 8.0
		var radius := 15.0 + float(i % 3) * 5.0 + pulse
		var spark := p + Vector2(cos(angle), sin(angle)) * radius
		draw_rect(Rect2(spark, Vector2(2, 2)), color)
	draw_rect(Rect2(p.x - 3, p.y - 17, 6, 2), color)
	draw_rect(Rect2(p.x - 6, p.y - 14, 12, 2), color)
	draw_rect(Rect2(p.x - 2, p.y - 23, 4, 4), Color("#fff0c2"))

func _draw_keeper_wake() -> void:
	# Keep the Rootkeeper's established character silhouette; only its puzzle seals use the new atlas.
	var bob := sin(ambient_clock * 1.2) * 2.0
	draw_circle(Vector2(320, 138 + bob), 34.0 + sin(ambient_clock * 1.6) * 2.0, Color(0.72, 0.66, 0.88, 0.10))
	draw_rect(Rect2(302, 112 + bob, 36, 44), Color("#3b344e"))
	draw_rect(Rect2(296, 122 + bob, 48, 40), Color("#51465f"))
	draw_rect(Rect2(306, 98 + bob, 28, 28), Color("#8c829b"))
	draw_rect(Rect2(310, 108 + bob, 5, 4), Color("#e8d9b7"))
	draw_rect(Rect2(325, 108 + bob, 5, 4), Color("#e8d9b7"))
	draw_rect(Rect2(312, 120 + bob, 16, 3), Color("#302b3c"))
	draw_rect(Rect2(290, 156 + bob, 60, 18), Color("#292638"))
	draw_rect(Rect2(284, 170 + bob, 72, 7), Color("#7d718d"))
	for i in range(5):
		var ray_angle := ambient_clock * 0.25 + float(i) * TAU / 5.0
		var ray_point := Vector2(320, 136 + bob) + Vector2(cos(ray_angle), sin(ray_angle)) * 45.0
		draw_rect(Rect2(ray_point, Vector2(3, 3)), Color("#e6d5a9"))
	var trial_progress := int(inventory_manager.puzzle_states.get("rootkeeper_trial", 0))
	var seal_points := [Vector2(160, 210), Vector2(240, 210), Vector2(320, 210), Vector2(400, 210), Vector2(480, 210)]
	for i in range(seal_points.size()):
		var p: Vector2 = seal_points[i]
		var lit := inventory_manager.has_quest_flag("rootkeeper_trial_solved") or i < trial_progress
		_draw_interactive_sprite(1, p, Vector2(32, 38), lit, float(i) * 0.8)
	draw_string(ThemeDB.fallback_font, Vector2(264, 326), "THE KEEPER’S WAKE", HORIZONTAL_ALIGNMENT_CENTER, 150.0, 9, Color("#d8cce0"))
func _draw_cinematic_mage(center: Vector2, frame: int) -> void:
	var step := float(frame % 4)
	var robe_color := Color("#45405b") if finale_emote_kind != "release" else Color("#52606a")
	draw_rect(Rect2(center.x - 8, center.y - 3, 16, 19), robe_color)
	draw_rect(Rect2(center.x - 6, center.y - 14, 12, 12), Color("#c7a98e"))
	draw_rect(Rect2(center.x - 9, center.y - 17, 18, 4), Color("#282236"))
	draw_rect(Rect2(center.x - 5, center.y - 22, 10, 5), Color("#6b547c"))
	var arm_y := center.y + (2.0 if frame % 2 == 0 else -2.0)
	draw_rect(Rect2(center.x - 13, arm_y, 5, 3), Color("#c7a98e"))
	draw_rect(Rect2(center.x + 8, arm_y, 5, 3), Color("#c7a98e"))
	draw_rect(Rect2(center.x - 7, center.y + 16, 5, 5 + step), Color("#242031"))
	draw_rect(Rect2(center.x + 2, center.y + 16, 5, 5 + (3.0 - step)), Color("#242031"))

func _draw_cinematic_rootkeeper(center: Vector2, frame: int) -> void:
	var rise := float(frame % 4) * 1.5
	draw_rect(Rect2(center.x - 13, center.y - 3 - rise, 26, 30), Color("#40384f"))
	draw_rect(Rect2(center.x - 18, center.y - 10 - rise, 36, 12), Color("#5c506d"))
	draw_rect(Rect2(center.x - 10, center.y - 26 - rise, 20, 18), Color("#8e829d"))
	draw_rect(Rect2(center.x - 7, center.y - 19 - rise, 4, 3), Color("#f1dcae"))
	draw_rect(Rect2(center.x + 3, center.y - 19 - rise, 4, 3), Color("#f1dcae"))
	for root_arm in range(4):
		var root_x := center.x - 12.0 + float(root_arm) * 8.0
		draw_line(Vector2(root_x, center.y + 18 - rise), Vector2(root_x + sin(float(frame) + float(root_arm)) * 9.0, center.y + 32), Color("#8a9b78"), 3.0)

func _draw_cinematic_companion(companion_id: String, center: Vector2, frame: int) -> void:
	var bob := float((frame + int(center.x)) % 3) * 1.5
	match companion_id:
		"candle_wisp":
			draw_rect(Rect2(center.x - 5, center.y - 2 - bob, 10, 13), Color("#7697aa"))
			draw_rect(Rect2(center.x - 4, center.y - 12 - bob, 8, 10), Color("#f0d69b"))
			draw_rect(Rect2(center.x - 2, center.y - 17 - bob, 4, 5), Color("#fff0c5"))
		"hush_moth":
			var wing := 5.0 + float(frame % 2) * 5.0
			draw_rect(Rect2(center.x - wing - 2, center.y - 5 - bob, wing, 9), Color("#9a83ad"))
			draw_rect(Rect2(center.x + 2, center.y - 5 - bob, wing, 9), Color("#c2a8cf"))
			draw_rect(Rect2(center.x - 2, center.y - 4 - bob, 4, 10), Color("#e0caa5"))
		"rootling":
			draw_rect(Rect2(center.x - 7, center.y - 5 - bob, 14, 13), Color("#5d7650"))
			for j in range(3):
				draw_line(Vector2(center.x - 5 + j * 5, center.y + 6 - bob), Vector2(center.x - 8 + j * 8, center.y + 16 + bob), Color("#9db27f"), 2.0)
			draw_rect(Rect2(center.x - 4, center.y - 1 - bob, 3, 3), Color("#ead7a5"))
			draw_rect(Rect2(center.x + 2, center.y - 1 - bob, 3, 3), Color("#ead7a5"))
		"stone_listener":
			draw_rect(Rect2(center.x - 7, center.y - 7 - bob, 14, 18), Color("#5d586b"))
			draw_rect(Rect2(center.x - 5, center.y - 12 - bob, 4, 6), Color("#8c8399"))
			draw_rect(Rect2(center.x + 1, center.y - 12 - bob, 4, 6), Color("#8c8399"))
			draw_arc(center, 12.0 + float(frame % 3) * 3.0, PI, TAU, 12, Color("#c7bfd5"), 1.0)
		"veil_watcher":
			draw_rect(Rect2(center.x - 7, center.y - 8 - bob, 14, 18), Color("#695878"))
			draw_rect(Rect2(center.x - 4, center.y - 3 - bob, 3, 3), Color("#f2e1bb"))
			draw_rect(Rect2(center.x + 2, center.y - 3 - bob, 3, 3), Color("#f2e1bb"))
			draw_line(center + Vector2(-7, 5 - bob), center + Vector2(-12, 16 + bob), Color("#bba7d0"), 2.0)
			draw_line(center + Vector2(7, 5 - bob), center + Vector2(12, 16 + bob), Color("#bba7d0"), 2.0)

func _draw_ending_cinematic() -> void:
	draw_rect(Rect2(0, 48, 640, 312), Color(0.035, 0.025, 0.07, 0.88))
	for i in range(28):
		var angle := ambient_clock * 0.12 + float(i) * TAU / 28.0
		var radius := 38.0 + float((i * 13) % 100)
		var star := Vector2(320, 190) + Vector2(cos(angle), sin(angle)) * radius
		draw_rect(Rect2(star, Vector2(2, 2)), Color("#cbb6df"))
	var frame := int(finale_cinematic_time * 5.0) % 4
	if finale_cinematic_stage <= 4:
		var companion_centers := [Vector2(204, 205), Vector2(260, 224), Vector2(320, 230), Vector2(380, 224), Vector2(436, 205)]
		var companion_ids := ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]
		for index in range(companion_ids.size()):
			_draw_cinematic_companion(companion_ids[index], companion_centers[index], frame + index)
		var keeper_y := 158.0 - minf(28.0, finale_cinematic_time * 2.0)
		_draw_cinematic_rootkeeper(Vector2(320, keeper_y), frame)
		var mage_x := 320.0 + sin(finale_cinematic_time * 0.8) * 12.0
		_draw_cinematic_mage(Vector2(mage_x, 268), frame)
		if finale_cinematic_stage >= 3:
			var ending_color := Color("#f2d49a") if finale_emote_kind == "dawn" else (Color("#b7d0df") if finale_emote_kind == "release" else Color("#d9b6ee"))
			for i in range(12):
				var orbit := ambient_clock * 0.8 + float(i) * TAU / 12.0
				var point := Vector2(320, 186) + Vector2(cos(orbit), sin(orbit)) * (54.0 + float(i % 3) * 9.0)
				draw_rect(Rect2(point, Vector2(3, 3)), ending_color)
			match finale_emote_kind:
				"dawn":
					draw_rect(Rect2(284, 152, 72, 4), Color("#d5a86f"))
					draw_rect(Rect2(294, 140, 52, 12), Color("#f0d49a"))
					draw_rect(Rect2(306, 130, 28, 10), Color("#fff0c5"))
					for ray in range(7):
						var ray_x := 288.0 + float(ray) * 10.0
						draw_line(Vector2(ray_x, 128), Vector2(ray_x + sin(ambient_clock + float(ray)) * 5.0, 112), Color("#e9c88c"), 2.0)
				"release":
					for companion_index in range(5):
						var lift_x := 204.0 + float(companion_index) * 58.0
						draw_line(Vector2(lift_x, 202), Vector2(lift_x + sin(ambient_clock + float(companion_index)) * 9.0, 112 - float((frame + companion_index) % 4) * 5.0), Color("#b9d5e4"), 2.0)
						draw_rect(Rect2(lift_x - 2, 108 - float((frame + companion_index) % 4) * 5.0, 4, 4), Color("#e4f0f2"))
				"secret":
					draw_rect(Rect2(312, 104, 16, 16), Color("#ead5f5"))
					draw_rect(Rect2(306, 110, 28, 4), Color("#bca0d5"))
					draw_rect(Rect2(318, 98, 4, 28), Color("#fff0ff"))
					draw_line(Vector2(320, 126), Vector2(320, 184), Color("#b998d4"), 3.0)
	elif finale_cinematic_stage == 5:
		draw_rect(Rect2(80, 92, 480, 210), Color("#191525"))
		draw_rect(Rect2(88, 100, 464, 2), Color("#8b769e"))
		draw_rect(Rect2(88, 292, 464, 2), Color("#8b769e"))
		draw_string(ThemeDB.fallback_font, Vector2(230, 142), "DEADONION", HORIZONTAL_ALIGNMENT_CENTER, 180.0, 20, Color("#e9d6b9"))
		draw_string(ThemeDB.fallback_font, Vector2(222, 174), "CREDITS", HORIZONTAL_ALIGNMENT_CENTER, 196.0, 12, Color("#cbb7d8"))
		draw_string(ThemeDB.fallback_font, Vector2(138, 210), "WORLD · CHARACTERS · FIVE VOICES", HORIZONTAL_ALIGNMENT_CENTER, 364.0, 10, Color("#e1d4e6"))
		draw_string(ThemeDB.fallback_font, Vector2(160, 242), "THANK YOU FOR REMEMBERING", HORIZONTAL_ALIGNMENT_CENTER, 320.0, 9, Color("#b6a7c7"))
	else:
		draw_rect(Rect2(52, 86, 536, 226), Color("#171321"))
		draw_rect(Rect2(60, 94, 520, 2), Color("#c2a6d4"))
		draw_string(ThemeDB.fallback_font, Vector2(176, 154), "DEADONION", HORIZONTAL_ALIGNMENT_CENTER, 288.0, 24, Color("#f0dcb9"))
		draw_string(ThemeDB.fallback_font, Vector2(182, 190), "JOURNEY COMPLETE", HORIZONTAL_ALIGNMENT_CENTER, 276.0, 13, Color("#d3c0e1"))
		draw_string(ThemeDB.fallback_font, Vector2(148, 244), "THE AFTERGLOW CHAMBER IS OPEN", HORIZONTAL_ALIGNMENT_CENTER, 344.0, 10, Color("#b8a8c9"))

func _draw_ngplus_crown_reward() -> void:
	if not is_instance_valid(player):
		return
	var crown_position := player.global_position + Vector2(0, -22)
	var shimmer := int(ambient_clock * 5.0) % 2
	draw_rect(Rect2(crown_position + Vector2(-7, 0), Vector2(14, 3)), Color("#d5ad70"))
	draw_rect(Rect2(crown_position + Vector2(-6, -4), Vector2(3, 5)), Color("#f1d69a"))
	draw_rect(Rect2(crown_position + Vector2(-1, -6), Vector2(3, 7)), Color("#f1d69a"))
	draw_rect(Rect2(crown_position + Vector2(4, -4), Vector2(3, 5)), Color("#f1d69a"))
	if shimmer == 0:
		draw_rect(Rect2(crown_position + Vector2(-1, -9), Vector2(3, 2)), Color("#fff0c9"))

func _draw_material_detail_pass() -> void:
	# Fine pixel clusters add material depth without blurring the pixel-art silhouette.
	var palettes := [
		[Color("#59465f"), Color("#9a7180"), Color("#30263d")],
		[Color("#53604a"), Color("#9a9b70"), Color("#29382d")],
		[Color("#52647b"), Color("#b1a58f"), Color("#30394b")],
		[Color("#79618b"), Color("#c3a1c7"), Color("#352b49")],
		[Color("#477b87"), Color("#a0c6c3"), Color("#243d49")]
	]
	var palette: Array = palettes[0]
	if room_index == 5 or room_index == 11:
		palette = palettes[1]
	elif room_index == 7 or room_index == 8:
		palette = palettes[2]
	elif room_index == 6 or room_index == 12 or room_index == 13:
		palette = palettes[3]
	elif room_index == 4:
		palette = palettes[4]
	# Broken tile edges, mineral flecks and tiny reflected highlights.
	for y in range(58, 356, 16):
		for x in range(8, 632, 16):
			var seed := x * 37 + y * 19 + room_index * 113
			var edge_color: Color = palette[2]
			if seed % 5 == 0:
				draw_rect(Rect2(x + 1, y + 14, 11, 1), Color(edge_color.r, edge_color.g, edge_color.b, 0.52))
			if seed % 7 == 0:
				draw_rect(Rect2(x + 2 + posmod(seed, 7), y + 3 + posmod(seed / 7, 8), 2, 1), Color(palette[0].r, palette[0].g, palette[0].b, 0.9))
				draw_rect(Rect2(x + 4 + posmod(seed, 5), y + 4 + posmod(seed / 11, 7), 1, 1), Color(palette[1].r, palette[1].g, palette[1].b, 0.8))
			if seed % 17 == 0:
				draw_rect(Rect2(x + 7, y + 7, 3, 1), Color(palette[1].r, palette[1].g, palette[1].b, 0.38))
				draw_rect(Rect2(x + 9, y + 8, 1, 2), Color(palette[1].r, palette[1].g, palette[1].b, 0.3))
	# Room-wide handcrafted pixel clusters: bevels, mineral seams and themed inlays.
	# Every mark is snapped to the 1 px logical grid; no filtered gradients or vector blur.
	var room_accent: Color = palette[1]
	var deep_accent: Color = palette[2]
	for tile_y in range(64, 352, 16):
		for tile_x in range(0, 640, 16):
			var tile_seed: int = tile_x * 61 + tile_y * 37 + room_index * 997
			var tile_kind: int = posmod(tile_seed, 11)
			# Uneven top/left bevels and dark lower/right edges make each slab read as stone.
			if tile_kind != 0:
				draw_rect(Rect2(tile_x + 1, tile_y + 1, 11 + posmod(tile_seed, 4), 1), Color(room_accent.r, room_accent.g, room_accent.b, 0.30))
				draw_rect(Rect2(tile_x + 14, tile_y + 2, 1, 11), Color(deep_accent.r, deep_accent.g, deep_accent.b, 0.58))
				draw_rect(Rect2(tile_x + 2, tile_y + 14, 12, 1), Color(deep_accent.r, deep_accent.g, deep_accent.b, 0.48))
			# Hand-placed-looking chips and hairline fractures, deterministically varied per room.
			if tile_kind == 1 or tile_kind == 6:
				draw_rect(Rect2(tile_x + 3 + posmod(tile_seed, 5), tile_y + 4, 3, 1), Color(room_accent.r, room_accent.g, room_accent.b, 0.72))
				draw_rect(Rect2(tile_x + 7 + posmod(tile_seed / 5, 4), tile_y + 5, 1, 3), Color(deep_accent.r, deep_accent.g, deep_accent.b, 0.82))
			elif tile_kind == 3:
				draw_rect(Rect2(tile_x + 4, tile_y + 7, 1, 4), Color(deep_accent.r, deep_accent.g, deep_accent.b, 0.72))
				draw_rect(Rect2(tile_x + 5, tile_y + 10, 4, 1), Color(room_accent.r, room_accent.g, room_accent.b, 0.52))
			# A few rare material-specific pixels give rooms their own identity.
			if (room_index == 5 or room_index == 11) and tile_kind == 4:
				draw_rect(Rect2(tile_x + 5, tile_y + 8, 2, 4), Color("#8ba978", 0.82))
				draw_rect(Rect2(tile_x + 7, tile_y + 7, 3, 1), Color("#c1c58b", 0.62))
			elif (room_index == 4 or room_index == 16) and tile_kind == 8:
				draw_rect(Rect2(tile_x + 5, tile_y + 5, 1, 5), Color("#a8d9e8", 0.82))
				draw_rect(Rect2(tile_x + 6, tile_y + 7, 3, 1), Color("#d7f0ef", 0.68))
			elif (room_index == 15 or room_index == 18) and tile_kind == 9:
				draw_rect(Rect2(tile_x + 5, tile_y + 6, 5, 1), Color("#a7c27c", 0.72))
				draw_rect(Rect2(tile_x + 7, tile_y + 7, 1, 4), Color("#77965f", 0.82))
			elif (room_index == 6 or room_index == 20 or room_index == 21) and tile_kind == 10:
				draw_rect(Rect2(tile_x + 6, tile_y + 5, 1, 5), Color("#b5a6e2", 0.72))
				draw_rect(Rect2(tile_x + 4, tile_y + 7, 5, 1), Color("#e2d6f1", 0.62))
	# A hand-built border with chipped highlights gives the room a stronger frame.
	draw_rect(Rect2(0, 48, 640, 2), Color("#0a0810"))
	draw_rect(Rect2(0, 49, 640, 1), Color(palette[0].r, palette[0].g, palette[0].b, 0.7))
	draw_rect(Rect2(0, 350, 640, 2), Color("#0b0911"))
	for x in range(12, 632, 32):
		var chip := posmod(x * 13 + room_index * 29, 9)
		if chip < 3:
			draw_rect(Rect2(x, 351, 2 + chip, 1), Color(palette[1].r, palette[1].g, palette[1].b, 0.55))
	# Sparse inlaid fragments make each floor feel hand-authored, not procedurally noisy.
	for index in range(14):
		var px := float(24 + posmod(index * 83 + room_index * 31, 590))
		var py := float(76 + posmod(index * 47 + room_index * 23, 254))
		var glint := Color(palette[1].r, palette[1].g, palette[1].b, 0.48)
		draw_rect(Rect2(px, py, 3, 1), glint)
		draw_rect(Rect2(px + 1, py - 1, 1, 3), Color(glint.r, glint.g, glint.b, 0.32))
	if room_index == 5 or room_index == 12:
		for root_index in range(9):
			var root_x := 34.0 + float(root_index) * 72.0
			var root_y := 326.0 + sin(float(root_index) * 1.7 + ambient_clock * 0.25) * 3.0
			draw_rect(Rect2(root_x, root_y, 7, 1), Color("#77936d", 0.55))
			draw_rect(Rect2(root_x + 5, root_y - 2, 2, 2), Color("#a7b98a", 0.48))

func _draw_companion_rewards() -> void:
	if not is_instance_valid(player):
		return
	var center := player.global_position + Vector2(0, -31)
	var ids := ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"]
	var colors := [Color("#e6a45e"), Color("#c6b9e8"), Color("#91b879"), Color("#9bb7ca"), Color("#a58cae")]
	for index in range(ids.size()):
		if not bool(inventory_manager.puzzle_states.get("ngplus_reward_" + ids[index], false)):
			continue
		var angle := ambient_clock * 0.7 + float(index) * TAU / 5.0
		var point := center + Vector2(cos(angle) * 21.0, sin(angle) * 9.0)
		var texture: Texture2D = companion_textures.get(ids[index])
		if texture != null:
			var sprite_size := Vector2(18, 22)
			draw_texture_rect(texture, Rect2(point - sprite_size * 0.5, sprite_size), false)
		draw_circle(point, 8.0, Color(colors[index].r, colors[index].g, colors[index].b, 0.10))

func _draw_fivefold_crossing() -> void:
	for i in range(5):
		var center := Vector2(120.0 + float(i) * 100.0, 180.0)
		var companion_id: String = ["candle_wisp", "hush_moth", "rootling", "stone_listener", "veil_watcher"][i]
		var completed := inventory_manager.has_quest_flag("ngplus_companion_" + companion_id)
		var pulse := sin(ambient_clock * 2.0 + float(i)) * 2.0
		draw_rect(Rect2(center + Vector2(-17, -17), Vector2(34, 34)), Color("#40334d") if completed else Color("#292336"))
		draw_rect(Rect2(center + Vector2(-10, -10), Vector2(20, 20)), Color("#d5c0e8") if completed else Color("#75617f"))
		draw_rect(Rect2(center + Vector2(-3, -3 + pulse), Vector2(6, 6)), Color("#fff0c9"))
		draw_string(ThemeDB.fallback_font, center + Vector2(-30, 34), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 60.0, 9, Color("#e4d2ec"))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(20, 270, 48, 56), Rect2(0, 11 * 32, 32, 32))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(572, 270, 48, 56), Rect2(32, 11 * 32, 32, 32))
	draw_string(ThemeDB.fallback_font, Vector2(230, 292), "FIVEFOLD CROSSING · CYCLE %d" % inventory_manager.new_game_plus_cycle(), HORIZONTAL_ALIGNMENT_CENTER, 180.0, 11, Color("#e2d1e9"))
	draw_string(ThemeDB.fallback_font, Vector2(250, 318), "FIVE MEMORIES · FIVE TRIALS", HORIZONTAL_ALIGNMENT_CENTER, 140.0, 8, Color("#b8a8c9"))

func _draw_mirror_orchard() -> void:
	var points := [Vector2(200, 190), Vector2(320, 190), Vector2(440, 190)]
	for i in range(points.size()):
		var aligned := inventory_manager.has_quest_flag("ngplus_mirror_gate") or int(inventory_manager.puzzle_states.get("ngplus_mirror_sequence", 0)) > [2, 0, 1].find(i)
		_draw_interactive_sprite(2, points[i], Vector2(48, 64), aligned, float(i) * 0.9)
	_draw_interactive_sprite(5, Vector2(44, 298), Vector2(48, 56), true, 0.2)
	_draw_interactive_sprite(5, Vector2(596, 298), Vector2(48, 56), inventory_manager.has_quest_flag("ngplus_mirror_gate"), 0.8)
	draw_string(ThemeDB.fallback_font, Vector2(242, 292), "MIRROR ORCHARD · CYCLE %d" % inventory_manager.new_game_plus_cycle(), HORIZONTAL_ALIGNMENT_CENTER, 156.0, 11, Color("#d3e1e8"))
	draw_string(ThemeDB.fallback_font, Vector2(252, 318), "RIGHT · LEFT · CENTRE", HORIZONTAL_ALIGNMENT_CENTER, 136.0, 8, Color("#9db5c0"))
func _unlock_bestiary_origin(entry_id: String) -> void:
	var origins := {
		"hollowling": ["HOLLOWLING", "It formed where the first traveller's shadow was cut away from its owner."],
		"thorn_stalker": ["THORN STALKER", "It grew from the Rain Archive's first broken index."],
		"ash_wraith": ["ASH WRAITH", "It is the last warmth of a candle extinguished before the Conservatory was built."],
		"root_crowned": ["THE ROOT-CROWNED", "The crown was once a seed planted beneath the Cathedral."],
		"mirror_abbess": ["THE MIRROR ABBESS", "The Abbess began as one reflection that refused to disappear."],
		"eclipse_seraph": ["THE ECLIPSE SERAPH", "It was shaped from the shadow cast by the first star in the Crucible."],
		"crownroot_warden": ["CROWNROOT WARDEN", "The Warden grew around the first buried crown to keep its oldest promise."],
		"glass_choir_matron": ["GLASS CHOIR MATRON", "The Matron is a chorus of forgotten faces compressed into one crystal body."],
		"nullstar_archon": ["NULLSTAR ARCHON", "The Archon guarded the silence between the last star and the first new light."],
		"afterglow_guardian": ["AFTERGLOW GUARDIAN", "The Guardian is the combined echo of three completed cycles."]
	}
	if not origins.has(entry_id):
		return
	var lore_flag := "bestiary_lore_" + entry_id
	if inventory_manager.has_quest_flag(lore_flag):
		return
	var lore: Array = origins[entry_id]
	inventory_manager.record_event(lore_flag, "Rare origin recovered: " + str(lore[0]) + ". " + str(lore[1]))
	_notify_bestiary_discovery(str(lore[0]), true)

func _grant_combat_reward(enemy: Dictionary) -> void:
	var flag := "enemy_defeated_" + str(enemy.id)
	if inventory_manager.has_quest_flag(flag):
		return
	var reward := 2 if str(enemy.kind) == "hollowling" else (3 if str(enemy.kind) == "thorn" else 4)
	inventory_manager.puzzle_states["combat_shards"] = int(inventory_manager.puzzle_states.get("combat_shards", 0)) + reward
	var rare_item := "ashglass_heart" if str(enemy.kind) == "hollowling" else ("thornbound_sigil" if str(enemy.kind) == "thorn" else "wraithveil_cloak")
	var item_added := inventory_manager.add_item(rare_item)
	if not item_added and not inventory_manager.has_item(rare_item):
		var pending: Array = inventory_manager.puzzle_states.get("pending_rare_rewards", [])
		if not pending.has(rare_item):
			pending.append(rare_item)
		inventory_manager.puzzle_states["pending_rare_rewards"] = pending
	if item_added:
		rare_reward_cinematic_name = inventory_manager.item_name(rare_item)
		rare_reward_cinematic_time = 2.4
		if is_instance_valid(ambience_audio):
			ambience_audio.call("play_sfx", "rare_relic")
	inventory_manager.record_event(flag, str(enemy.name) + " defeated. Earned %d Ash Shards%s." % [reward, " and " + inventory_manager.item_name(rare_item) if item_added else " · relic waiting in journal"])
	if journal_panel.visible and journal_page == "bestiary":
		_update_journal_ui()
	inventory_manager.save_game()
	message_label.text = "VICTORY · +%d ASH SHARDS%s" % [reward, " · " + inventory_manager.item_name(rare_item) if item_added else " · RARE RELIC STORED"]
	var enemy_origin_id := "thorn_stalker" if str(enemy.kind) == "thorn" else ("ash_wraith" if str(enemy.kind) == "wraith" else "hollowling")
	_unlock_bestiary_origin(enemy_origin_id)


func _begin_hostile_death(enemy: Dictionary) -> void:
	enemy.alive = false
	enemy.dying = true
	enemy.death_time = 0.0
	enemy.windup = 0.0
	enemy.recovery = 0.0
	hostile_death_effects.append({"position": enemy.position, "kind": str(enemy.kind), "room": int(enemy.room), "time": 0.0, "life": 0.9})
	queue_redraw()

func _update_hostile_death_effects(delta: float) -> void:
	for enemy in hostile_creatures:
		if bool(enemy.get("dying", false)):
			enemy.death_time = float(enemy.get("death_time", 0.0)) + delta
			if float(enemy.death_time) >= 0.9:
				enemy.dying = false
	for i in range(hostile_death_effects.size() - 1, -1, -1):
		var effect: Dictionary = hostile_death_effects[i]
		effect.time = float(effect.time) + delta
		effect.life = maxf(0.0, float(effect.life) - delta)
		if float(effect.life) <= 0.0:
			hostile_death_effects.remove_at(i)
		else:
			hostile_death_effects[i] = effect


func _update_hostile_creatures(delta: float) -> void:
	for index in range(hostile_creatures.size()):
		var enemy: Dictionary = hostile_creatures[index]
		if (not bool(enemy.alive) and not bool(enemy.get("dying", false))) or int(enemy.room) != room_index:
			continue
		if bool(enemy.get("dying", false)):
			continue
		enemy.phase = float(enemy.phase) + delta
		enemy.cooldown = maxf(0.0, float(enemy.cooldown) - delta)
		enemy.anim_time = float(enemy.get("anim_time", 0.0)) + delta
		if float(enemy.get("recovery", 0.0)) > 0.0:
			enemy.recovery = maxf(0.0, float(enemy.recovery) - delta)
		var position: Vector2 = enemy.position
		var distance := position.distance_to(player.global_position)
		if distance <= 190.0:
			var bestiary_flag := "bestiary_seen_" + str(enemy.kind)
			var species_name := "Hollowling" if str(enemy.kind) == "hollowling" else ("Thorn Stalker" if str(enemy.kind) == "thorn" else "Ash Wraith")
			_record_bestiary_entry(bestiary_flag, species_name, "First field encounter: " + species_name + ". The bestiary has begun a new entry.")
		if float(enemy.windup) > 0.0:
			enemy.windup = maxf(0.0, float(enemy.windup) - delta)
			if float(enemy.windup) <= 0.0:
				var direction := (player.global_position - position).normalized()
				match str(enemy.kind):
					"thorn":
						hostile_projectiles.append({"position": position, "velocity": direction * 105.0, "life": 1.7, "room": room_index, "kind": "thorn"})
					"wraith":
						var target_position: Vector2 = enemy.get("target_position", player.global_position)
						var target_direction := (target_position - position).normalized()
						var landing := target_position + target_direction * 34.0
						enemy.position = landing
						if landing.distance_to(player.global_position) < 46.0:
							_damage_player(1, "The Ash Wraith tears through the veil.")
					_:
						if distance < 42.0:
							enemy.dash = direction * 82.0
				enemy.cooldown = 2.0 if str(enemy.kind) == "thorn" else 1.8
				enemy.recovery = 0.72
		elif distance < 178.0 and float(enemy.cooldown) <= 0.0:
			enemy.windup = 0.72 if str(enemy.kind) == "thorn" else (0.9 if str(enemy.kind) == "wraith" else 0.58)
			if str(enemy.kind) == "wraith":
				enemy.target_position = player.global_position
			enemy.dash = Vector2.ZERO
		elif distance < 190.0:
			var speed := 27.0 if str(enemy.kind) == "thorn" else (18.0 if str(enemy.kind) == "wraith" else 21.0)
			position = position.move_toward(player.global_position, delta * speed)
		else:
			position = position.move_toward(enemy.origin, delta * 12.0)
		var dash: Vector2 = enemy.get("dash", Vector2.ZERO)
		if dash.length() > 2.0:
			position += dash * delta
			enemy.dash = dash.move_toward(Vector2.ZERO, delta * 180.0)
		enemy.position = position
		hostile_creatures[index] = enemy

func _update_hostile_projectiles(delta: float) -> void:
	for index in range(hostile_projectiles.size() - 1, -1, -1):
		var shot: Dictionary = hostile_projectiles[index]
		if int(shot.room) != room_index:
			continue
		shot.position += shot.velocity * delta
		shot.life = float(shot.life) - delta
		if Vector2(shot.position).distance_to(player.global_position) < 17.0:
			_damage_player(1, "A thorn shard finds its mark.")
			shot.life = 0.0
		if float(shot.life) <= 0.0:
			hostile_projectiles.remove_at(index)
		else:
			hostile_projectiles[index] = shot

func _draw_hostile_creatures() -> void:
	for effect in hostile_death_effects:
		if int(effect.get("room", room_index)) != room_index:
			continue
		var ep: Vector2 = effect.position
		var t := float(effect.time)
		for mote in range(8):
			var angle := TAU * float(mote) / 8.0 + t * 2.2
			var radius := 8.0 + t * 34.0
			var mote_pos := ep + Vector2(cos(angle), sin(angle)) * radius
			draw_rect(Rect2(mote_pos.x-1.5,mote_pos.y-1.5,3,3),Color(0.82,0.72,0.94,1.0-t/0.9))
	for shot in hostile_projectiles:
		if int(shot.room) == room_index:
			var q: Vector2 = shot.position
			draw_colored_polygon(PackedVector2Array([q+Vector2(0,-7),q+Vector2(7,0),q+Vector2(0,7),q+Vector2(-7,0)]),Color("#c2d58a"))
	for enemy in hostile_creatures:
		if int(enemy.room) != room_index or (not bool(enemy.alive) and not bool(enemy.get("dying", false))):
			continue
		var p: Vector2 = enemy.position
		var kind := str(enemy.kind)
		var species_index := 0 if kind == "hollowling" else (1 if kind == "thorn" else 2)
		var anim_row := 0
		if bool(enemy.get("dying", false)):
			anim_row = 3
		elif float(enemy.windup) > 0.0:
			anim_row = 1
		elif float(enemy.get("recovery", 0.0)) > 0.0:
			anim_row = 2
		var frame := posmod(int(float(enemy.get("anim_time", 0.0)) * (8.0 if anim_row == 1 else 4.0)), 3)
				var bob := sin(float(enemy.phase) * 5.0) * 1.5
		if hostile_atlas != null and anim_row < 3:
			var source := Rect2((species_index * 3 + frame) * 48, anim_row * 48, 48, 48)
			draw_texture_rect_region(hostile_atlas, Rect2(p.x - 24.0, p.y - 30.0 + bob, 48.0, 48.0), source, Color.WHITE)
		var hit_flash: float = float(enemy.get("hit_flash", 0.0))
		if hit_flash > 0.0:
			var hit_strength: float = clampf(hit_flash / 0.34, 0.0, 1.0)
			draw_rect(Rect2(p.x - 19.0, p.y - 24.0, 38.0, 34.0), Color(1.0, 0.78, 0.72, hit_strength * 0.42), true)
		elif bool(enemy.get("dying", false)):
			var fade := 1.0 - clampf(float(enemy.get("death_time", 0.0)) / 0.9, 0.0, 1.0)
			draw_set_transform(Vector2(p.x, p.y - 20.0), 0.0, Vector2(fade, fade))
			draw_circle(Vector2.ZERO, 15.0, Color(0.72,0.58,0.82,fade))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_circle(p, 12.0, Color("#69536f"))
		if bool(enemy.get("dying", false)):
			continue
		# Crisp species-specific pixel accents layered over the atlas frames.
		var eye_glow := 0.55 + 0.25 * sin(float(enemy.get("anim_time", 0.0)) * 7.0)
		if kind == "hollowling":
			draw_rect(Rect2(p.x-8,p.y-15,5,3),Color(0.94,0.72,0.82,eye_glow))
			draw_rect(Rect2(p.x+3,p.y-15,5,3),Color(0.94,0.72,0.82,eye_glow))
			draw_line(p+Vector2(-16,-4),p+Vector2(-22,8),Color("#79627f"),2.0)
			draw_line(p+Vector2(16,-4),p+Vector2(22,8),Color("#79627f"),2.0)
		elif kind == "thorn":
			for spike in range(3):
				var sx := p.x - 12.0 + float(spike)*12.0
				draw_colored_polygon(PackedVector2Array([Vector2(sx-3,p.y-18),Vector2(sx,p.y-27),Vector2(sx+3,p.y-18)]),Color("#9a9b69"))
			draw_rect(Rect2(p.x-7,p.y-10,4,3),Color("#f0c77e",eye_glow))
			draw_rect(Rect2(p.x+3,p.y-10,4,3),Color("#f0c77e",eye_glow))
		else:
			draw_arc(p+Vector2(0,5),18.0,PI*0.12,PI*0.88,18,Color(0.72,0.66,0.91,0.38),2.0)
			draw_rect(Rect2(p.x-6,p.y-12,4,3),Color("#d8d1ff",eye_glow))
			draw_rect(Rect2(p.x+2,p.y-12,4,3),Color("#d8d1ff",eye_glow))
		if float(enemy.get("recovery", 0.0)) > 0.0:
			draw_arc(p+Vector2(0,13),17.0,0.0,TAU,24,Color(0.75,0.68,0.88,0.18),1.0)
		var ratio := float(enemy.hp) / float(enemy.max_hp)
		draw_rect(Rect2(p.x-14,p.y-34,28,4),Color("#302431"))
		draw_rect(Rect2(p.x-14,p.y-34,28.0*ratio,4),Color("#cf8295"))
		if float(enemy.windup) > 0.0:
			draw_arc(p,25.0,0.0,TAU,24,Color("#f08a9c"),2.0)
			draw_rect(Rect2(p.x-2,p.y-29,4,4),Color("#ffe0d0"))

func _damage_player(amount: int, reason: String) -> void:
	if combat_invulnerability > 0.0:
		return
	if room_index >= 15 and room_index <= 17 and not inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
		arena_boss_flawless = false
	combat_health = maxi(0, combat_health - amount)
	combat_invulnerability = 1.1
	message_label.text = reason + "  VITALITY %d/%d" % [combat_health, combat_max_health]
	if combat_health <= 0:
		combat_health = combat_max_health
		player.global_position = Vector2(110, 300) if room_index >= 11 else Vector2(320, 300)
		player.velocity = Vector2.ZERO
		message_label.text = "Your companions guide you back. Vitality restored."
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_sfx", "mirror")
	queue_redraw()

func _update_guardian_battle(_delta: float) -> void:
	var sequence: Array = _ngplus_boss_sequence()
	var progress := int(inventory_manager.puzzle_states.get("ngplus_boss_sequence", 0))
	boss_phase = 1 + int(floor(float(progress) * 3.0 / float(maxi(1, sequence.size()))))
	if boss_attack_timer <= 0.0 and boss_attack_windup <= 0.0:
		var patterns := ["root_bloom", "root_lash", "root_bloom"] if boss_phase == 1 else (["mirror_lance", "mirror_split", "mirror_lance"] if boss_phase == 2 else ["eclipse_wave", "cross", "seeking"])
		guardian_attack_kind = str(patterns[guardian_attack_pattern_index % patterns.size()])
		guardian_attack_pattern_index += 1
		guardian_attack_target = player.global_position
		boss_attack_windup = 1.25 if boss_phase == 1 else 1.05
		var phase_interval := 5.0 if boss_phase == 1 else (4.0 if boss_phase == 2 else 3.1)
		boss_attack_timer = phase_interval if inventory_manager.difficulty_level() == 0 else (phase_interval - 0.4 if inventory_manager.difficulty_level() == 1 else phase_interval - 0.8)
		message_label.text = "GUARDIAN: " + guardian_attack_kind.to_upper() + " — MOVE BEFORE THE LIGHT BREAKS."

func _resolve_guardian_attack() -> void:
	boss_attack_flash = 0.55
	var center := Vector2(320, 150)
	var hit := false
	match guardian_attack_kind:
		"pulse", "root_bloom", "eclipse_wave":
			var radius := 112.0 if boss_phase == 1 else (136.0 if boss_phase == 2 else 148.0)
			hit = player.global_position.distance_to(center) <= radius
		"root_lash":
			var root_offset := player.global_position - center
			hit = absf(root_offset.x) < 30.0 or absf(root_offset.y) < 30.0
		"mirror_lance":
			hit = player.global_position.distance_to(guardian_attack_target) <= 64.0
		"mirror_split":
			var mirror_offset := player.global_position - center
			hit = absf(mirror_offset.x - mirror_offset.y) < 28.0 or absf(mirror_offset.x + mirror_offset.y) < 28.0
		"cross":
			var cross_offset := player.global_position - center
			var lane_width := 23.0 if boss_phase < 3 else 30.0
			hit = absf(cross_offset.x) < lane_width or absf(cross_offset.y) < lane_width
		"seeking":
			var radius := 62.0 if boss_phase < 3 else 78.0
			hit = player.global_position.distance_to(guardian_attack_target) <= radius
	if hit:
		_damage_player(1, "The Guardian's " + guardian_attack_kind + " catches you.")
	else:
		message_label.text = "Guardian pattern avoided."
	if is_instance_valid(ambience_audio):
		ambience_audio.call("play_sfx", "fivefold")
	queue_redraw()

func _draw_guardian_attack() -> void:
	if room_index != 13 or inventory_manager.has_quest_flag("ngplus_boss_complete"):
		return
	var center := Vector2(320, 150)
	if boss_attack_windup > 0.0:
		var progress := 1.0 - boss_attack_windup / 1.25
		if guardian_attack_kind in ["pulse", "root_bloom", "eclipse_wave"]:
			var radius := 112.0 if boss_phase == 1 else (136.0 if boss_phase == 2 else 148.0)
			draw_arc(center,26.0+progress*radius,0.0,TAU,48,Color(0.94,0.38,0.55,0.3+progress*0.5),3.0)
			if guardian_attack_kind == "root_bloom":
				for lane in range(8):
					var angle := TAU * float(lane) / 8.0
					draw_line(center, center + Vector2(cos(angle), sin(angle)) * (30.0 + progress * 130.0), Color(0.63,0.78,0.48,0.25+progress*0.3), 3.0)
		elif guardian_attack_kind == "root_lash":
			var width := 5.0 + progress * 25.0
			draw_rect(Rect2(center.x-width,48,width*2.0,312),Color(0.58,0.76,0.43,0.14+progress*0.25))
			draw_rect(Rect2(0,center.y-width,640,width*2.0),Color(0.58,0.76,0.43,0.14+progress*0.25))
		elif guardian_attack_kind == "mirror_lance":
			draw_line(center, guardian_attack_target, Color(0.72,0.88,0.96,0.18+progress*0.65), 2.0+progress*4.0)
			draw_arc(guardian_attack_target,18.0+progress*46.0,0.0,TAU,32,Color("#d9f3ff"),2.0)
		elif guardian_attack_kind == "mirror_split":
			var width := 8.0+progress*24.0
			draw_line(Vector2(0,48),Vector2(640,360),Color(0.65,0.84,0.96,0.16+progress*0.3),width)
			draw_line(Vector2(640,48),Vector2(0,360),Color(0.65,0.84,0.96,0.16+progress*0.3),width)
		elif guardian_attack_kind == "cross":
			var width := 10.0+progress*15.0
			draw_rect(Rect2(0,center.y-width,640,width*2.0),Color(0.94,0.38,0.55,0.13+progress*0.2))
			draw_rect(Rect2(center.x-width,48,width*2.0,312),Color(0.94,0.38,0.55,0.13+progress*0.2))
		else:
			draw_circle(guardian_attack_target,18.0+progress*44.0,Color(0.94,0.38,0.55,0.10+progress*0.18))
			draw_arc(guardian_attack_target,18.0+progress*44.0,0.0,TAU,32,Color("#f08a9c"),3.0)
	elif boss_attack_flash > 0.0:
		draw_arc(center,128.0,0.0,TAU,48,Color(1.0,0.55,0.68,boss_attack_flash),5.0)


func _arena_boss_name() -> String:
	return ["THE ROOT-CROWNED", "THE MIRROR ABBESS", "THE ECLIPSE SERAPH"][clampi(room_index - 15, 0, 2)]

func _arena_boss_reward() -> String:
	return ["verdant_heart", "prism_of_silence", "eclipse_mantle"][clampi(room_index - 15, 0, 2)]

func _arena_boss_max_hp() -> int:
	return 8 if inventory_manager.difficulty_level() == 0 else (10 if inventory_manager.difficulty_level() == 1 else 12)

func _arena_boss_phase() -> int:
	var hp := _arena_boss_hp()
	var maximum := _arena_boss_max_hp()
	if arena_boss_flawless and arena_boss_secret_phase_seen:
		return 4
	return 1 if hp > maximum * 2 / 3 else (2 if hp > maximum / 3 else 3)

func _arena_boss_hp() -> int:
	return int(inventory_manager.puzzle_states.get("arena_boss_hp_" + str(room_index), _arena_boss_max_hp()))

func _damage_arena_boss(relic_id: String) -> void:
	var flag := "arena_boss_" + str(room_index) + "_complete"
	if inventory_manager.has_quest_flag(flag) or arena_boss_windup > 0.0:
		message_label.text = "Wait for the boss to finish its attack."
		return
	if player.global_position.distance_to(Vector2(320, 150)) > 190.0:
		message_label.text = "Move closer to strike the arena keeper."
		return
	var hp := maxi(0, _arena_boss_hp() - (2 if relic_id in ["ember_locket", "sealed_relic"] else 1))
	if arena_boss_flawless and hp <= 2 and not arena_boss_secret_phase_seen:
		arena_boss_secret_phase_seen = true
		arena_boss_cinematic_time = 2.8
		arena_boss_cinematic_elapsed = 0.0
		arena_boss_cinematic_kind = "secret_phase"
		arena_boss_timer = 2.4
		message_label.text = "THE SEALED ASPECT AWAKENS — SECRET PHASE IV"
		ambience_audio.call("play_sfx", "secret")
	inventory_manager.puzzle_states["arena_boss_hp_" + str(room_index)] = hp
	arena_boss_flash = 0.65
	arena_boss_timer = minf(arena_boss_timer, 1.0)
	message_label.text = _arena_boss_name() + " staggered · %d / %d" % [hp, _arena_boss_max_hp()]
	ambience_audio.call("play_sfx", "boss_strike")
	if hp <= 0:
		inventory_manager.record_event(flag, _arena_boss_name() + " was defeated in its own sealed arena.")
		_sync_bestiary_trophies()
		_unlock_bestiary_origin(["root_crowned", "mirror_abbess", "eclipse_seraph"][room_index - 15])
		if journal_panel.visible and journal_page == "bestiary":
			_update_journal_ui()
		var reward := _arena_boss_reward()
		if inventory_manager.add_item(reward):
			inventory_manager.record_event("arena_reward_" + reward, "Victory relic recovered: " + inventory_manager.item_name(reward) + ".")
			message_label.text = "VICTORY · " + inventory_manager.item_name(reward)
		else:
			inventory_manager.record_event("arena_reward_pending_" + reward, "Victory recorded. The relic waits at the arena altar until the satchel has room.")
			message_label.text = "Victory! Make room and claim the relic at the altar."
		if arena_boss_flawless:
			var perfect_reward: String = ["root_crown_essence", "abbess_reflection", "seraph_starheart"][room_index - 15]
			if inventory_manager.add_item(perfect_reward):
				inventory_manager.record_event("arena_perfect_reward_" + perfect_reward, "Flawless victory keepsake recovered: " + inventory_manager.item_name(perfect_reward) + ".")
			else:
				inventory_manager.puzzle_states["arena_perfect_reward_pending_" + str(room_index)] = perfect_reward
				inventory_manager.record_event("arena_perfect_reward_pending_" + str(room_index), "Flawless victory earned a second keepsake; it waits at the altar until the satchel has room.")
			inventory_manager.record_event("arena_perfect_" + str(room_index), "Flawless victory: no arena strike touched the wanderer.")
		arena_boss_cinematic_time = 7.2
		arena_boss_cinematic_elapsed = 0.0
		arena_boss_cinematic_kind = "finisher"
		arena_boss_finisher_cue_mask = 0
		arena_boss_camera_shake = 0.0
		if is_instance_valid(arena_boss_camera):
			arena_boss_camera_zoom_base = arena_boss_camera.zoom
		arena_boss_windup = 0.0
		arena_boss_timer = 999.0
		ambience_audio.call("play_boss_finisher", room_index - 15)
	_update_inventory_ui()
	inventory_manager.save_game()
	queue_redraw()


func _post_arena_rune_points(chamber_id: int) -> Array:
	match chamber_id:
		18:
			return [Vector2(200, 190), Vector2(320, 190), Vector2(440, 190)]
		19:
			return [Vector2(440, 190), Vector2(200, 190), Vector2(320, 190)]
		_:
			return [Vector2(320, 190), Vector2(440, 190), Vector2(200, 190)]

func _post_arena_reward_id(chamber_id: int) -> String:
	return ["crownroot_tear", "abbess_mirrorheart", "seraph_choir_ember"][chamber_id - 18]

func _advance_post_arena_trial(chamber_id: int, rune_index: int) -> void:
	var progress_key := "post_arena_trial_progress_" + str(chamber_id)
	var progress := int(inventory_manager.puzzle_states.get(progress_key, 0))
	var sequence := [0, 1, 2] if chamber_id == 18 else ([2, 0, 1] if chamber_id == 19 else [1, 2, 0])
	if inventory_manager.has_quest_flag("post_arena_trial_" + str(chamber_id)):
		message_label.text = "The three runes have already given their answer."
		return
	if rune_index == sequence[progress]:
		progress += 1
		inventory_manager.puzzle_states[progress_key] = progress
		message_label.text = "The chamber remembers. %d / 3" % progress
		ambience_audio.call("play_sfx", "secret_chime")
		if progress >= 3:
			inventory_manager.record_event("post_arena_trial_" + str(chamber_id), "Completed the hidden three-rune trial in " + ROOM_NAMES[chamber_id] + ".")
			message_label.text = "THE HIDDEN MEMORY OPENS — return to the central seal for its relic."
	else:
		inventory_manager.puzzle_states[progress_key] = 0
		message_label.text = "The memory fractures. The sequence begins again."
		ambience_audio.call("play_sfx", "mirror")
	inventory_manager.save_game()
	queue_redraw()

func _complete_post_arena_trial(chamber_id: int) -> void:
	if not inventory_manager.has_quest_flag("post_arena_trial_" + str(chamber_id)):
		message_label.text = "Three runes must answer in the correct order first."
		return
	var pending_boss_reward_key := "secret_boss_reward_pending_" + str(chamber_id)
	var pending_boss_reward := str(inventory_manager.puzzle_states.get(pending_boss_reward_key, ""))
	if not pending_boss_reward.is_empty() and inventory_manager.add_item(pending_boss_reward):
		inventory_manager.puzzle_states.erase(pending_boss_reward_key)
		inventory_manager.record_event("secret_boss_reward_" + pending_boss_reward, "Claimed the secret boss relic: " + inventory_manager.item_name(pending_boss_reward) + ".")
		message_label.text = "SECRET RELIC CLAIMED · " + inventory_manager.item_name(pending_boss_reward)
		ambience_audio.call("play_sfx", "rare_reward")
		_update_inventory_ui()
		inventory_manager.save_game()
		return
	var reward := _post_arena_reward_id(chamber_id)
	if inventory_manager.has_item(reward):
		message_label.text = "This chamber's relic is already in your satchel."
		return
	if inventory_manager.add_item(reward):
		inventory_manager.record_event("post_arena_relic_" + str(chamber_id), "Recovered the rare relic " + inventory_manager.item_name(reward) + ".")
		message_label.text = "RARE RELIC CLAIMED · " + inventory_manager.item_name(reward)
		ambience_audio.call("play_sfx", "rare_reward")
	else:
		message_label.text = "Your satchel is full. Return after making room."
	_update_inventory_ui()
	inventory_manager.save_game()

func _secret_boss_index() -> int:
	return clampi(room_index - 18, 0, 2)

func _secret_boss_names() -> Array:
	return ["CROWNROOT WARDEN", "GLASS CHOIR MATRON", "NULLSTAR ARCHON"]

func _secret_boss_rewards() -> Array:
	return ["crownroot_warden", "glass_choir_matron", "nullstar_archon"]

func _secret_boss_hp() -> int:
	return int(inventory_manager.puzzle_states.get("secret_boss_hp_" + str(room_index), 12))

func _secret_boss_phase() -> int:
	var hp := _secret_boss_hp()
	return 1 if hp > 8 else (2 if hp > 4 else 3)

func _update_secret_arena_boss(delta: float) -> void:
	secret_boss_animation += delta
	secret_boss_flash = maxf(0.0, secret_boss_flash - delta)
	var boss_flag := "secret_boss_" + str(room_index) + "_complete"
	if inventory_manager.has_quest_flag(boss_flag) or secret_boss_death_time > 0.0 or secret_boss_intro_time > 0.0:
		return
	secret_boss_timer = maxf(0.0, secret_boss_timer - delta)
	if secret_boss_windup > 0.0:
		secret_boss_windup = maxf(0.0, secret_boss_windup - delta)
		if secret_boss_windup <= 0.0:
			_resolve_secret_boss_attack()
	elif secret_boss_timer <= 0.0:
		var index := _secret_boss_index()
		var phase := _secret_boss_phase()
		var patterns := [
			[["crown_bloom", "thorn_arc"], ["root_cage", "thorn_arc"], ["crown_bloom", "root_cage", "thorn_arc"]],
			[["glass_chorus", "mirror_step"], ["shard_hymn", "mirror_step"], ["glass_chorus", "shard_hymn", "mirror_step"]],
			[["null_pulse", "starfall"], ["void_orbit", "starfall"], ["null_pulse", "void_orbit", "starfall"]]
		]
		var phase_patterns: Array = patterns[index][phase - 1]
		secret_boss_attack = str(phase_patterns[secret_boss_pattern_index % phase_patterns.size()])
		secret_boss_pattern_index += 1
		secret_boss_target = player.global_position
		secret_boss_windup = [1.05, 0.92, 0.82][index] - float(phase - 1) * 0.12
		secret_boss_timer = [3.7, 3.3, 2.9][index]
		message_label.text = str(_secret_boss_names()[index]) + " prepares " + secret_boss_attack.to_upper() + " — evade!"

func _resolve_secret_boss_attack() -> void:
	var offset := player.global_position - Vector2(320, 150)
	var hit := false
	match secret_boss_attack:
		"crown_bloom", "glass_chorus", "null_pulse":
			hit = offset.length() < (112.0 if secret_boss_attack == "crown_bloom" else 136.0)
		"thorn_arc":
			hit = absf(offset.y - offset.x * 0.45) < 30.0
		"root_cage":
			hit = absf(offset.x) < 34.0 and absf(offset.y) < 105.0
		"mirror_step":
			hit = player.global_position.distance_to(secret_boss_target) < 54.0
		"shard_hymn":
			hit = absf(offset.x + offset.y * 0.65) < 30.0 or absf(offset.x - offset.y * 0.65) < 30.0
		"void_orbit":
			hit = absf(offset.length() - 96.0) < 28.0
		"starfall":
			hit = player.global_position.distance_to(secret_boss_target) < 68.0
	if hit:
		_damage_player(1, str(_secret_boss_names()[_secret_boss_index()]) + " releases " + secret_boss_attack + ".")
	else:
		message_label.text = str(_secret_boss_names()[_secret_boss_index()]) + " attack avoided."
	secret_boss_flash = 0.5
	secret_boss_hit_time = 0.48
	var cues := ["crownroot_roar", "glass_chime", "nullstar_pulse"]
	ambience_audio.call("play_sfx", cues[_secret_boss_index()])
	queue_redraw()

func _damage_secret_arena_boss(relic_id: String) -> void:
	var flag := "secret_boss_" + str(room_index) + "_complete"
	if inventory_manager.has_quest_flag(flag) or secret_boss_windup > 0.0:
		message_label.text = "Wait for the secret keeper's attack to finish."
		return
	if player.global_position.distance_to(Vector2(320, 150)) > 190.0:
		message_label.text = "Move closer to strike the secret keeper."
		return
	var damage := 2 if relic_id in ["ember_locket", "sealed_relic"] else 1
	var hp := maxi(0, _secret_boss_hp() - damage)
	inventory_manager.puzzle_states["secret_boss_hp_" + str(room_index)] = hp
	secret_boss_flash = 0.7
	secret_boss_hit_time = 0.62
	secret_boss_timer = minf(secret_boss_timer, 0.9)
	ambience_audio.call("play_sfx", "boss_strike")
	if hp <= 0:
		var reward := str(_secret_boss_rewards()[_secret_boss_index()])
		var boss_index := _secret_boss_index()
		var ending_ids := ["secret_ending_crownroot", "secret_ending_glass_choir", "secret_ending_nullstar"]
		var ending_texts := ["THE ROOT REMEMBERS · The Warden returns its crown to the buried garden. A new root of dawn grows where its throne stood.", "THE LAST TRUE REFLECTION · The Matron releases every stolen face. The chamber keeps one clear mirror for the traveller.", "THE QUIET BETWEEN STARS · The Archon extinguishes its final orbit. Beyond the dark, a small star begins to answer."]
		secret_boss_ending_caption = ending_texts[boss_index]
		secret_boss_finisher_kind = ["root_crownfall", "mirror_unweaving", "nullstar_rekindling"][boss_index]
		secret_boss_death_time = 5.8
		secret_boss_death_elapsed = 0.0
		secret_boss_player_frozen = true
		player.set_physics_process(false)
		inventory_manager.record_event(flag, str(_secret_boss_names()[boss_index]) + " was defeated in the secret arena.")
		_sync_bestiary_trophies()
		_unlock_bestiary_origin(["crownroot_warden", "glass_choir_matron", "nullstar_archon"][boss_index])
		if journal_panel.visible and journal_page == "bestiary":
			_update_journal_ui()
		inventory_manager.record_event(ending_ids[boss_index], secret_boss_ending_caption)
		_refresh_secret_endings_unlocks()
		var ending_cues := ["secret_root_ending", "secret_glass_ending", "secret_null_ending"]
		ambience_audio.call("play_sfx", ending_cues[boss_index])
		if inventory_manager.add_item(reward):
			inventory_manager.record_event("secret_boss_reward_" + reward, "Secret boss relic recovered: " + inventory_manager.item_name(reward) + ".")
			message_label.text = "SECRET VICTORY · " + inventory_manager.item_name(reward)
		else:
			inventory_manager.puzzle_states["secret_boss_reward_pending_" + str(room_index)] = reward
			inventory_manager.record_event("secret_boss_reward_pending_" + reward, "Secret victory recorded. The exclusive relic waits at the memory seal until the satchel has room.")
			message_label.text = "SECRET VICTORY — make room and return to the memory seal for the relic."
		ambience_audio.call("play_sfx", "rare_reward")
	else:
		message_label.text = str(_secret_boss_names()[_secret_boss_index()]) + " · PHASE %d · %d / 12" % [_secret_boss_phase(), hp]
	_update_inventory_ui()
	inventory_manager.save_game()
	queue_redraw()

func _draw_secret_arena_boss() -> void:
	var index := _secret_boss_index()
	var center := Vector2(320, 143)
	var palette: Color = [Color("#a8c77d"), Color("#9bd9ed"), Color("#d6a0d4")][index]
	var pulse := 0.5 + 0.5 * sin(secret_boss_animation * (1.7 + float(index) * 0.25))
	var complete := inventory_manager.has_quest_flag("secret_boss_" + str(room_index) + "_complete")
	var hp := _secret_boss_hp()
	draw_rect(Rect2(0, 48, 640, 312), Color(0.035, 0.025, 0.045, 0.42))
	for ring in range(5):
		draw_arc(center, 38.0 + ring * 24.0 + pulse * 5.0, 0.0, TAU, 48, Color(palette, 0.10 + pulse * 0.08), 2.0)
	var atlas: Texture2D = secret_boss_atlases[index]
	var frame_row := 1 if secret_boss_windup > 0.0 else (2 if secret_boss_flash > 0.0 else 0)
	var frame_column := posmod(int(secret_boss_animation * (7.0 if frame_row == 1 else 4.0)), 4)
	var source := Rect2(float(frame_column) * 48.0, float(frame_row) * 48.0, 48.0, 48.0)
	if atlas != null:
		draw_texture_rect_region(atlas, Rect2(272, 78, 96, 96), source)
	draw_string(ThemeDB.fallback_font, Vector2(204, 65), str(_secret_boss_names()[index]), HORIZONTAL_ALIGNMENT_CENTER, 232, 12, palette)
	draw_string(ThemeDB.fallback_font, Vector2(242, 260), "PHASE %d · VITALITY %d / 12" % [_secret_boss_phase(), hp], HORIZONTAL_ALIGNMENT_CENTER, 156, 9, Color("#f0d9e8"))
	for bar in range(12):
		draw_rect(Rect2(232 + bar * 15, 282, 12, 6), palette if bar < hp else Color("#45313f"))
	if complete:
		draw_circle(center, 52.0 + pulse * 9.0, Color(palette, 0.14))
		draw_string(ThemeDB.fallback_font, Vector2(242, 315), "SECRET SEAL RESTORED", HORIZONTAL_ALIGNMENT_CENTER, 156, 9, palette)
	else:
		draw_string(ThemeDB.fallback_font, Vector2(230, 315), "CAST DURING RECOVERY · DODGE THE PATTERN", HORIZONTAL_ALIGNMENT_CENTER, 180, 8, Color("#d6c9df"))
	if secret_boss_windup > 0.0:
		var progress := 1.0 - secret_boss_windup / 1.1
		if index == 0:
			for thorn in range(9):
				var angle := TAU * float(thorn) / 9.0 + secret_boss_animation
				var point := center + Vector2(cos(angle), sin(angle)) * (40.0 + progress * 100.0)
				draw_rect(Rect2(point.x - 3, point.y - 7, 6, 14), Color(palette, 0.65))
		elif index == 1:
			for shard in range(7):
				var x := 80.0 + float(shard) * 80.0
				draw_line(Vector2(x, 58), Vector2(640.0 - x, 350), Color(palette, 0.28 + progress * 0.35), 3.0)
		else:
			draw_arc(center, 24.0 + progress * 145.0, 0.0, TAU, 48, Color(palette, 0.3 + progress * 0.4), 4.0)
	if secret_boss_hit_time > 0.0:
		var hit_alpha := clampf(secret_boss_hit_time / 0.48, 0.0, 1.0)
		for shard in range(8):
			var hit_angle := TAU * float(shard) / 8.0 + secret_boss_animation
			var hit_origin := center + Vector2(cos(hit_angle), sin(hit_angle)) * (30.0 + (1.0 - hit_alpha) * 28.0)
			draw_line(hit_origin, hit_origin + Vector2(cos(hit_angle), sin(hit_angle)) * 13.0, Color(1.0, 0.92, 0.86, hit_alpha), 3.0)
	if secret_boss_flash > 0.0:
		draw_arc(center, 110.0, 0.0, TAU, 48, Color(1.0, 0.9, 1.0, secret_boss_flash), 4.0)
	if secret_boss_intro_time > 0.0:
		_draw_secret_boss_intro(index, center, palette)
	if secret_boss_death_time > 0.0:
		_draw_secret_boss_finisher(index, center, palette)

func _draw_secret_boss_intro(index: int, center: Vector2, accent: Color) -> void:
	var progress := clampf(1.0 - secret_boss_intro_time / 5.2, 0.0, 1.0)
	var alpha := minf(1.0, minf(progress * 3.5, (1.0 - progress) * 3.0 + 0.15))
	var titles := ["THE ROOT BELOW THE FIRST ROOT", "A THOUSAND FACES, ONE VOICE", "THE STAR THAT UNMADE THE SKY"]
	var lines := ["THE CROWN WAS NEVER BURIED.", "EVERY SHARD REMEMBERS A NAME.", "DARKNESS IS NOT THE END OF LIGHT."]
	draw_rect(Rect2(0, 48, 640, 312), Color(0.015, 0.012, 0.025, 0.78 * alpha))
	for ray in range(7):
		var angle := TAU * float(ray) / 7.0 + secret_boss_intro_elapsed * 0.18
		var reach := 80.0 + progress * 190.0
		draw_line(center - Vector2(cos(angle), sin(angle)) * reach, center + Vector2(cos(angle), sin(angle)) * reach, Color(accent, 0.28 * alpha), 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(135, 160), lines[index], HORIZONTAL_ALIGNMENT_CENTER, 370, 10, Color("#e8d9ed", alpha))
	draw_string(ThemeDB.fallback_font, Vector2(110, 190), titles[index], HORIZONTAL_ALIGNMENT_CENTER, 420, 17, Color(accent, alpha))
	draw_string(ThemeDB.fallback_font, Vector2(225, 222), "THE SEALED CHAMBER AWAKENS", HORIZONTAL_ALIGNMENT_CENTER, 190, 8, Color("#c7b9d1", alpha))

func _draw_secret_boss_finisher(index: int, center: Vector2, accent: Color) -> void:
	var progress := clampf(1.0 - secret_boss_death_time / 5.8, 0.0, 1.0)
	var alpha := clampf(1.0 - progress * 0.72, 0.0, 1.0)
	draw_rect(Rect2(0, 48, 640, 312), Color(0.01, 0.008, 0.02, 0.78 * minf(1.0, progress * 4.0)))
	match secret_boss_finisher_kind:
		"root_crownfall":
			for root in range(11):
				var x := 52.0 + float(root) * 54.0
				var rise := progress * (45.0 + float(root % 4) * 16.0)
				draw_line(Vector2(x, 305), Vector2(x + sin(progress * 8.0 + root) * 12.0, 305 - rise), Color("#9fc77c", alpha), 4.0)
			for leaf in range(9):
				var angle := TAU * float(leaf) / 9.0 + progress * 4.0
				var point := center + Vector2(cos(angle), sin(angle)) * (20.0 + progress * 115.0)
				draw_rect(Rect2(point.x - 3, point.y - 5, 6, 10), Color("#d9c47d", alpha))
		"mirror_unweaving":
			for shard in range(13):
				var angle := TAU * float(shard) / 13.0
				var start := center + Vector2(cos(angle), sin(angle)) * (18.0 + progress * 34.0)
				var finish := center + Vector2(cos(angle), sin(angle)) * (35.0 + progress * 145.0)
				draw_colored_polygon(PackedVector2Array([start, start + Vector2(5, -12), finish + Vector2(2, 3), finish + Vector2(-4, 8)]), Color("#a9e3ed", alpha * 0.72))
		"nullstar_rekindling":
			for orbit in range(5):
				var radius := 20.0 + progress * (35.0 + orbit * 24.0)
				draw_arc(center, radius, progress * 2.0 + orbit, progress * 2.0 + orbit + PI * 1.45, 32, Color("#d9a8e4", alpha * 0.8), 3.0)
			for star in range(17):
				var angle := TAU * float(star) / 17.0 - progress * 3.0
				var point := center + Vector2(cos(angle), sin(angle)) * (25.0 + progress * 150.0)
				draw_rect(Rect2(point.x - 2, point.y - 2, 4, 4), Color("#f0d7a1", alpha))
	if progress > 0.24:
		draw_string(ThemeDB.fallback_font, Vector2(100, 255), _secret_boss_names()[index] + " · DEFEATED", HORIZONTAL_ALIGNMENT_CENTER, 440, 14, Color(accent, alpha))
	if progress > 0.48:
		draw_string(ThemeDB.fallback_font, Vector2(90, 282), secret_boss_ending_caption, HORIZONTAL_ALIGNMENT_CENTER, 460, 9, Color("#eee0ed", alpha))

func _draw_post_arena_chamber() -> void:
	var pulse := 0.5 + 0.5 * sin(ambient_clock * 1.6)
	var accent := Color("#a8c77d") if room_index == 18 else (Color("#9bd9ed") if room_index == 19 else Color("#d9a0c4"))
	draw_rect(Rect2(54, 72, 532, 228), Color("#111522"))
	draw_rect(Rect2(66, 84, 508, 204), Color("#202438"), false, 3.0)
	for column in range(13):
		var x := 82.0 + float(column) * 40.0
		draw_line(Vector2(x, 90), Vector2(x + sin(ambient_clock + column) * 7.0, 278), Color(accent.r, accent.g, accent.b, 0.14), 2.0)
	var points := _post_arena_rune_points(room_index)
	for rune_index in range(points.size()):
		var point: Vector2 = points[rune_index]
		var active := int(inventory_manager.puzzle_states.get("post_arena_trial_progress_" + str(room_index), 0)) > rune_index
		var rune_color := accent if active else Color(accent.r, accent.g, accent.b, 0.48)
		draw_circle(point, 19.0 + pulse * 3.0, Color(rune_color.r, rune_color.g, rune_color.b, 0.12))
		draw_rect(Rect2(point.x - 7, point.y - 7, 14, 14), rune_color, false, 2.0)
		draw_line(point + Vector2(-10, 0), point + Vector2(10, 0), rune_color, 2.0)
		draw_line(point + Vector2(0, -10), point + Vector2(0, 10), rune_color, 2.0)
	draw_circle(Vector2(320, 245), 28.0 + pulse * 4.0, Color(accent.r, accent.g, accent.b, 0.13))
	draw_arc(Vector2(320, 245), 36.0 + pulse * 3.0, 0.0, TAU, 36, accent, 2.0)
	draw_string(ThemeDB.fallback_font, Vector2(275, 295), "MEMORY SEAL", HORIZONTAL_ALIGNMENT_CENTER, 90, 8, accent)
	draw_string(ThemeDB.fallback_font, Vector2(225, 112), ROOM_NAMES[room_index].to_upper(), HORIZONTAL_ALIGNMENT_CENTER, 190, 11, accent)
	draw_string(ThemeDB.fallback_font, Vector2(250, 330), "RETURN TO THE ARENA", HORIZONTAL_ALIGNMENT_CENTER, 140, 9, Color("#b5a8bd"))

func _update_boss_finisher_camera(delta: float) -> void:
	if not is_instance_valid(arena_boss_camera):
		return
	var progress := clampf(arena_boss_cinematic_elapsed / 7.2, 0.0, 1.0)
	var impact_pulse := 0.0
	for impact_time in [0.92, 2.76, 4.60, 6.44]:
		impact_pulse = maxf(impact_pulse, maxf(0.0, 1.0 - absf(arena_boss_cinematic_elapsed - impact_time) / 0.22))
	var target_zoom := arena_boss_camera_zoom_base * (1.0 + 0.10 * sin(progress * PI) + impact_pulse * 0.055)
	arena_boss_camera.zoom = arena_boss_camera.zoom.lerp(target_zoom, minf(1.0, delta * 7.0))
	arena_boss_camera_shake = maxf(arena_boss_camera_shake - delta * 24.0, impact_pulse * 5.0)
	var shake_phase := arena_boss_cinematic_elapsed * 47.0
	arena_boss_camera.offset = Vector2(sin(shake_phase) * arena_boss_camera_shake, cos(shake_phase * 1.31) * arena_boss_camera_shake * 0.62)

func _update_boss_finisher_cues() -> void:
	var elapsed := arena_boss_cinematic_elapsed
	var cue_times := [0.92, 2.76, 4.60, 6.44]
	var cue_kinds := ["finisher_impact", "finisher_shatter", "finisher_impact", "finisher_release"]
	for cue_index in range(cue_times.size()):
		var cue_bit := 1 << cue_index
		if elapsed >= cue_times[cue_index] and (arena_boss_finisher_cue_mask & cue_bit) == 0:
			arena_boss_finisher_cue_mask |= cue_bit
			if is_instance_valid(ambience_audio):
				ambience_audio.call("play_sfx", cue_kinds[cue_index])
			arena_boss_camera_shake = 8.0 if cue_index == 3 else 5.5

func _update_arena_boss(delta: float) -> void:
	arena_boss_animation += delta
	arena_boss_intro = maxf(0.0, arena_boss_intro - delta)
	arena_boss_flash = maxf(0.0, arena_boss_flash - delta)
	if inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
		return
	arena_boss_timer = maxf(0.0, arena_boss_timer - delta)
	if arena_boss_windup > 0.0:
		arena_boss_windup = maxf(0.0, arena_boss_windup - delta)
		if arena_boss_windup <= 0.0:
			_resolve_arena_boss_attack()
	elif arena_boss_timer <= 0.0:
		var phase := _arena_boss_phase()
		var pattern_sets := [
			[["root_bloom", "root_lash"], ["root_lash", "seedfall"], ["root_bloom", "seedfall", "root_lash"], ["root_bloom", "seedfall", "root_lash"]],
			[["mirror_lance", "mirror_split"], ["mirror_split", "shard_rain"], ["mirror_lance", "shard_rain", "mirror_split"], ["mirror_lance", "mirror_split", "shard_rain"]],
			[["eclipse_wave", "cross"], ["cross", "starfall"], ["eclipse_wave", "starfall", "cross"], ["eclipse_wave", "cross", "starfall"]]
		]
		var patterns: Array = pattern_sets[room_index - 15][phase - 1]
		arena_boss_attack = str(patterns[arena_boss_pattern_index % patterns.size()])
		arena_boss_pattern_index += 1
		arena_boss_target = player.global_position
		arena_boss_windup = (0.72 if phase == 4 else (1.25 if room_index == 15 else (1.05 if room_index == 16 else 0.9)))
		arena_boss_timer = (2.65 if phase == 4 else (4.6 if room_index == 15 else (3.9 if room_index == 16 else 3.3)))
		message_label.text = _arena_boss_name() + " prepares " + arena_boss_attack.to_upper() + " — evade!"

func _resolve_arena_boss_attack() -> void:
	var offset := player.global_position - Vector2(320, 150)
	var hit := false
	match arena_boss_attack:
		"root_bloom", "eclipse_wave":
			hit = offset.length() < (122.0 if room_index == 15 else 150.0)
		"root_lash":
			hit = absf(offset.x) < 31.0 or absf(offset.y) < 31.0
		"seedfall", "starfall", "mirror_lance":
			hit = player.global_position.distance_to(arena_boss_target) < (58.0 if room_index == 15 else 76.0)
		"mirror_split":
			hit = absf(offset.x - offset.y) < 27.0 or absf(offset.x + offset.y) < 27.0
		"shard_rain":
			hit = absf(offset.x) < 25.0 or player.global_position.distance_to(arena_boss_target) < 48.0
		"cross":
			hit = absf(offset.x) < 28.0 or absf(offset.y) < 28.0
	if hit:
		_damage_player(1, _arena_boss_name() + " lands " + arena_boss_attack + ".")
	else:
		message_label.text = _arena_boss_name() + " attack avoided."
	arena_boss_flash = 0.5
	ambience_audio.call("play_sfx", "boss_strike")
	queue_redraw()

func _draw_arena_boss() -> void:
	var index := room_index - 15
	var titles := ["THE ROOT-CROWNED", "THE MIRROR ABBESS", "THE ECLIPSE SERAPH"]
	var palettes := [Color("#9ab978"), Color("#a9d8e6"), Color("#e8a4b8")]
	var accent: Color = palettes[index]
	var center := Vector2(320, 143)
	var phase := _arena_boss_phase()
	var pulse := 0.5 + 0.5 * sin(arena_boss_animation * (1.4 + float(index) * 0.25 + float(phase) * 0.18))
	var complete := inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete")
	var hp := _arena_boss_hp()
	draw_rect(Rect2(0, 48, 640, 312), Color(0.02, 0.035, 0.025, 0.16) if index == 0 else (Color(0.02, 0.035, 0.055, 0.16) if index == 1 else Color(0.06, 0.015, 0.04, 0.16)))
	for ring in range(5):
		draw_arc(center, 34.0 + float(ring) * 25.0 + pulse * (2.0 + float(index) + float(phase)), 0.0, TAU, 48, Color(accent.r, accent.g, accent.b, 0.10 + pulse * 0.09 + float(phase) * 0.025), 2.0)
	for pillar in range(6):
		var x := 46.0 + float(pillar) * 109.0
		var height := 55.0 + float((pillar + index) % 3) * 18.0
		draw_rect(Rect2(x, 48, 13, height), Color("#293b31") if index == 0 else (Color("#263b48") if index == 1 else Color("#402537")))
		draw_rect(Rect2(x - 4, 48 + height, 21, 5), Color(accent.r, accent.g, accent.b, 0.65))
	for shard in range(9):
		var angle := arena_boss_animation * (0.25 + float(index) * 0.08) + TAU * float(shard) / 9.0
		var orbit := center + Vector2(cos(angle), sin(angle)) * (70.0 + pulse * 8.0)
		draw_rect(Rect2(orbit.x - 2, orbit.y - 5, 4, 10), accent)
	if index == 0:
		for root_lane in range(7):
			var root_x := 38.0 + float(root_lane) * 94.0
			draw_line(Vector2(root_x, 350), Vector2(root_x + sin(arena_boss_animation + root_lane) * 24.0, 230), Color("#58794d"), 4.0)
			draw_line(Vector2(root_x + 5, 326), Vector2(root_x - 18, 296), Color("#8ba76b"), 2.0)
	elif index == 1:
		for mirror_index in range(5):
			var mirror_x := 84.0 + float(mirror_index) * 118.0
			draw_rect(Rect2(mirror_x, 88, 18, 126), Color(0.35, 0.62, 0.72, 0.18))
			draw_rect(Rect2(mirror_x - 3, 84, 24, 5), Color("#8ebdce"))
			draw_line(Vector2(mirror_x + 3, 98), Vector2(mirror_x + 15, 196), Color(0.72, 0.9, 0.96, 0.42), 2.0)
	else:
		for eclipse_shard in range(12):
			var shard_angle := TAU * float(eclipse_shard) / 12.0 - arena_boss_animation * 0.12
			var shard_point := center + Vector2(cos(shard_angle), sin(shard_angle)) * (132.0 + pulse * 12.0)
			draw_colored_polygon(PackedVector2Array([shard_point + Vector2(0, -9), shard_point + Vector2(5, 0), shard_point + Vector2(0, 9), shard_point + Vector2(-5, 0)]), Color("#9b547b"))
	for gate_x in [20.0, 580.0]:
		draw_rect(Rect2(gate_x, 276, 40, 54), Color("#302638"))
		draw_rect(Rect2(gate_x + 6, 282, 28, 48), Color(accent.r, accent.g, accent.b, 0.42))
		draw_rect(Rect2(gate_x + 17, 298, 6, 6), Color("#f0dfc2"))
	if complete:
		draw_rect(Rect2(288, 214, 64, 18), Color("#3d3449"))
		draw_rect(Rect2(296, 208, 48, 6), Color(accent.r, accent.g, accent.b, 0.8))
		draw_circle(Vector2(320, 206), 8.0 + pulse * 2.0, Color(accent.r, accent.g, accent.b, 0.28))
		_draw_boss_victory_aftermath(index, center, accent)
	var atlas: Texture2D = root_boss_atlas if index == 0 else (mirror_boss_atlas if index == 1 else eclipse_boss_atlas)
	var row := 0 if arena_boss_windup <= 0.0 else 1
	if arena_boss_flash > 0.0:
		row = 2
	var frame := posmod(int(arena_boss_animation * (8.0 if row == 1 else 4.0)), 4)
	if atlas != null:
		draw_texture_rect_region(atlas, Rect2(272, 72, 96, 96), Rect2(frame * 48, row * 48, 48, 48))
	draw_string(ThemeDB.fallback_font, Vector2(224, 66), titles[index], HORIZONTAL_ALIGNMENT_CENTER, 192, 12, accent)
	draw_string(ThemeDB.fallback_font, Vector2(244, 260), "PHASE %d · VITALITY %d / %d" % [phase, hp, _arena_boss_max_hp()], HORIZONTAL_ALIGNMENT_CENTER, 152, 9, Color("#f0d9e8"))
	for bar in range(_arena_boss_max_hp()):
		draw_rect(Rect2(244 + bar * 15, 286, 12, 5), accent if bar < hp else Color("#45313f"))
	draw_string(ThemeDB.fallback_font, Vector2(224, 318), "SEAL BROKEN · NEXT ARENA OPEN" if complete else "CAST DURING RECOVERY · DODGE TELEGRAPHS", HORIZONTAL_ALIGNMENT_CENTER, 192, 8, Color("#c7b9c9"))
	if arena_boss_intro > 0.0:
		var alpha := minf(1.0, arena_boss_intro / 2.4)
		draw_rect(Rect2(0, 48, 640, 312), Color(0.02, 0.015, 0.03, alpha * 0.76))
		var intro_lines := ["THE ROOTS REMEMBER YOUR NAME", "EVERY REFLECTION HAS A LAST FACE", "THE SKY CLOSES ITS FINAL EYE"]
		draw_string(ThemeDB.fallback_font, Vector2(180, 174), intro_lines[index], HORIZONTAL_ALIGNMENT_CENTER, 280, 10, Color(accent, alpha))
		draw_string(ThemeDB.fallback_font, Vector2(220, 198), titles[index], HORIZONTAL_ALIGNMENT_CENTER, 200, 16, Color(1.0, 0.92, 0.88, alpha))
	if arena_boss_cinematic_time > 0.0:
		var cinematic_alpha := minf(1.0, arena_boss_cinematic_time / 1.2)
		draw_rect(Rect2(0, 48, 640, 312), Color(0.015, 0.01, 0.025, cinematic_alpha * 0.78))
		var caption := "THE CROWN RETURNS TO THE ROOT" if index == 0 else ("THE LAST REFLECTION FALLS SILENT" if index == 1 else "THE NIGHT OPENS INTO DAWN")
		if arena_boss_cinematic_kind == "secret_phase":
			caption = "THE SEALED ASPECT AWAKENS · PHASE IV"
		elif arena_boss_flawless and arena_boss_cinematic_kind == "finisher":
			caption = "FLAWLESS · THE ARENA REMEMBERS"
		draw_string(ThemeDB.fallback_font, Vector2(150, 188), caption, HORIZONTAL_ALIGNMENT_CENTER, 340, 12, Color(accent, cinematic_alpha))
	if phase == 4 and not complete:
		_draw_arena_secret_phase(index, center, accent)
	if complete and arena_boss_cinematic_kind == "finisher" and arena_boss_cinematic_time > 0.0:
		_draw_arena_finisher(index, center, accent)



func _draw_boss_victory_aftermath(index: int, center: Vector2, accent: Color) -> void:
	var pulse := 0.5 + 0.5 * sin(arena_boss_animation * 1.7)
	var alpha := 0.22 + pulse * 0.12
	if index == 0:
		for root_index in range(7):
			var x := center.x - 42.0 + float(root_index) * 14.0
			var height := 18.0 + float((root_index * 5) % 17)
			draw_line(Vector2(x, center.y + 42.0), Vector2(x + sin(arena_boss_animation + root_index) * 5.0, center.y + 42.0 - height), Color("#8eaa67", alpha), 3.0)
		draw_circle(center + Vector2(0, 38), 9.0 + pulse * 2.0, Color("#b5d77c", alpha))
	elif index == 1:
		for shard_index in range(9):
			var angle := TAU * float(shard_index) / 9.0 + arena_boss_animation * 0.08
			var point := center + Vector2(cos(angle) * (22.0 + float(shard_index % 3) * 7.0), 28.0 + sin(angle) * 8.0)
			draw_colored_polygon(PackedVector2Array([point + Vector2(0, -6), point + Vector2(4, 0), point + Vector2(0, 6), point + Vector2(-4, 0)]), Color("#bdeeff", alpha))
		draw_arc(center + Vector2(0, 35), 18.0 + pulse * 3.0, 0.0, TAU, 24, Color("#d4f5ff", alpha), 2.0)
	else:
		draw_arc(center + Vector2(0, 34), 20.0 + pulse * 5.0, 0.0, TAU, 32, Color("#f0a7c3", alpha), 2.0)
		for ember_index in range(12):
			var angle := TAU * float(ember_index) / 12.0 - arena_boss_animation * 0.12
			var point := center + Vector2(cos(angle) * 29.0, 34.0 + sin(angle) * 11.0)
			draw_rect(Rect2(point.x - 2, point.y - 2, 4, 4), Color("#f5c5d5", alpha))
	draw_circle(center + Vector2(0, 48), 24.0 + pulse * 5.0, Color(accent.r, accent.g, accent.b, 0.035))

func _draw_arena_secret_phase(index: int, center: Vector2, accent: Color) -> void:
	var tick := int(arena_boss_animation * 12.0)
	var pulse := 0.5 + 0.5 * sin(arena_boss_animation * 5.0)
	if index == 0:
		for arm in range(8):
			var angle := TAU * float(arm) / 8.0 + arena_boss_animation * 0.42
			var start := center + Vector2(cos(angle), sin(angle)) * 34.0
			var finish := center + Vector2(cos(angle), sin(angle)) * (104.0 + pulse * 12.0)
			draw_line(start, finish, Color("#789d58", 0.72), 5.0)
			for leaf in range(3):
				var point := start.lerp(finish, 0.35 + float(leaf) * 0.22)
				draw_rect(Rect2(point.x - 3, point.y - 5, 6, 10), Color("#b5d77c"))
				draw_rect(Rect2(point.x - 1, point.y - 2, 2, 4), Color("#e5edb2"))
		for spike in range(9):
			var x := center.x - 40.0 + float(spike) * 10.0
			var height := 13.0 + float((spike + tick) % 3) * 5.0
			draw_rect(Rect2(x, center.y - 48.0 - height, 5, height), Color("#a9cf72"))
		draw_rect(Rect2(center.x - 16, center.y - 14, 32, 7), Color("#d4e99a"))
		draw_rect(Rect2(center.x - 10, center.y - 7, 20, 7), Color("#7d9d50"))
	elif index == 1:
		for shard in range(12):
			var angle := TAU * float(shard) / 12.0 - arena_boss_animation * 0.7
			var radius := 66.0 + float((shard + tick) % 4) * 9.0
			var point := center + Vector2(cos(angle), sin(angle)) * radius
			var size := 5.0 + float(shard % 3) * 2.0
			draw_rect(Rect2(point.x - size * 0.5, point.y - size, size, size * 2.0), Color("#d4f5ff", 0.85))
			draw_rect(Rect2(point.x - 1, point.y - size * 0.5, 2, size), Color("#ffffff"))
		for reflection in range(3):
			var offset := Vector2(float(reflection - 1) * (12.0 + pulse * 5.0), 0)
			draw_rect(Rect2(center + offset - Vector2(20, 34), Vector2(40, 68)), Color(0.55, 0.83, 0.94, 0.07))
			draw_rect(Rect2(center + offset - Vector2(15, 29), Vector2(30, 58)), Color(0.72, 0.93, 1.0, 0.08))
	elif index == 2:
		var eclipse_radius := 34.0 + pulse * 13.0
		draw_circle(center, eclipse_radius + 12.0, Color(0.9, 0.39, 0.61, 0.12))
		draw_circle(center, eclipse_radius, Color("#160d20"))
		draw_arc(center, eclipse_radius + 4.0, 0.0, TAU, 48, Color("#f0a2c2"), 4.0)
		for ray in range(16):
			var angle := TAU * float(ray) / 16.0 + arena_boss_animation * 0.16
			var inner := center + Vector2(cos(angle), sin(angle)) * (eclipse_radius + 12.0)
			var outer := center + Vector2(cos(angle), sin(angle)) * (eclipse_radius + 34.0 + float((ray + tick) % 3) * 7.0)
			draw_line(inner, outer, Color("#f2c0d0", 0.8), 3.0)
			draw_rect(Rect2(outer.x - 2, outer.y - 2, 4, 4), Color("#fff0d6"))
	for pixel in range(18):
		var angle := float(pixel) * 2.399 + arena_boss_animation * (0.25 + float(index) * 0.08)
		var radius := 48.0 + float((pixel * 7 + tick) % 67)
		var point := center + Vector2(cos(angle), sin(angle)) * radius
		draw_rect(Rect2(point.x, point.y, 3, 3), Color(accent, 0.55 + pulse * 0.35))


func _draw_arena_finisher(index: int, center: Vector2, accent: Color) -> void:
	var elapsed := arena_boss_cinematic_elapsed
	var progress := clampf(elapsed / 7.2, 0.0, 1.0)
	var pulse := 0.5 + 0.5 * sin(elapsed * 8.0)
	var sheets: Array[Texture2D] = [ROOT_FINISHER_SHEET, MIRROR_FINISHER_SHEET, ECLIPSE_FINISHER_SHEET]
	var sheet: Texture2D = sheets[clampi(index, 0, 2)]
	var frame_index := clampi(int(elapsed * (16.0 / 7.2)), 0, 15)
	var source_rect := Rect2(float(frame_index % 4) * 64.0, float(int(frame_index / 4)) * 64.0, 64.0, 64.0)
	var draw_size := Vector2(184.0, 184.0)
	var sprite_alpha := clampf(1.0 - maxf(0.0, progress - 0.78) * 3.0, 0.18, 1.0)
	draw_texture_rect_region(sheet, Rect2(center - draw_size * 0.5, draw_size), source_rect, Color(1.0, 1.0, 1.0, sprite_alpha))
	if index == 0:
		for root in range(13):
			var angle := TAU * float(root) / 13.0 + elapsed * 0.08
			var start_point := center + Vector2(cos(angle), sin(angle)) * (155.0 - progress * 92.0)
			var finish_point := center + Vector2(cos(angle), sin(angle)) * (24.0 + pulse * 9.0)
			draw_line(start_point, finish_point, Color("#638b4e", 0.45 * (1.0 - progress * 0.35)), 3.0)
	elif index == 1:
		for shard in range(12):
			var angle := TAU * float(shard) / 12.0 + elapsed * 0.16
			var distance := 62.0 + progress * (48.0 + float((shard * 11) % 70))
			var point := center + Vector2(cos(angle), sin(angle)) * distance
			draw_colored_polygon(PackedVector2Array([point + Vector2(0, -6), point + Vector2(4, 0), point + Vector2(0, 6), point + Vector2(-4, 0)]), Color("#bdeeff", 0.62 * (1.0 - progress * 0.3)))
	else:
		var radius := 22.0 + progress * 82.0
		draw_arc(center, radius, 0.0, TAU, 48, Color("#f0a7c3", 0.58 - progress * 0.2), 3.0)
		for ray in range(16):
			var angle := TAU * float(ray) / 16.0 + elapsed * 0.06
			var inner := center + Vector2(cos(angle), sin(angle)) * (radius + 7.0)
			var outer := center + Vector2(cos(angle), sin(angle)) * (radius + 20.0 + pulse * 12.0)
			draw_line(inner, outer, Color("#f4c5d5", 0.55 - progress * 0.2), 2.0)
	if frame_index in [0, 4, 8, 12, 15]:
		var impact_alpha := (1.0 - progress * 0.45) * (0.55 + pulse * 0.35)
		draw_arc(center, 46.0 + float(frame_index) * 4.0, 0.0, TAU, 48, Color(accent, impact_alpha), 3.0)
		draw_circle(center, 7.0 + pulse * 7.0, Color(accent, impact_alpha * 0.22))
	for pixel in range(24):
		var angle := float(pixel) * 2.399 + elapsed * (0.6 + float(index) * 0.1)
		var radius := 22.0 + fposmod(float(pixel) * 19.0 + elapsed * 54.0, 150.0)
		var point := center + Vector2(cos(angle), sin(angle)) * radius
		var alpha := clampf(1.0 - progress * 0.72, 0.12, 1.0)
		draw_rect(Rect2(point.x, point.y, 3, 3), Color(accent, alpha))


func _draw_arena_boss_attack() -> void:
	if room_index < 15 or room_index > 17 or inventory_manager.has_quest_flag("arena_boss_" + str(room_index) + "_complete"):
		return
	var center := Vector2(320, 150)
	if arena_boss_windup <= 0.0:
		if arena_boss_flash > 0.0:
			draw_arc(center, 132.0, 0.0, TAU, 48, Color(1.0, 0.82, 0.9, arena_boss_flash), 4.0)
		return
	var progress := 1.0 - arena_boss_windup / (1.25 if room_index == 15 else (1.05 if room_index == 16 else 0.9))
	var danger := Color("#9fc77d") if room_index == 15 else (Color("#9bd9ed") if room_index == 16 else Color("#ed9db6"))
	if arena_boss_attack in ["root_bloom", "eclipse_wave"]:
		draw_arc(center, 24.0 + progress * 140.0, 0.0, TAU, 48, Color(danger, 0.5), 3.0)
	elif arena_boss_attack in ["root_lash", "cross", "shard_rain"]:
		var width := 5.0 + progress * 22.0
		draw_rect(Rect2(center.x - width, 48, width * 2.0, 312), Color(danger, 0.22 + progress * 0.2))
		if arena_boss_attack != "root_lash":
			draw_rect(Rect2(0, center.y - width, 640, width * 2.0), Color(danger, 0.18 + progress * 0.2))
	elif arena_boss_attack == "mirror_split":
		draw_line(Vector2(0, 48), Vector2(640, 360), Color(danger, 0.2 + progress * 0.4), 8.0 + progress * 18.0)
		draw_line(Vector2(640, 48), Vector2(0, 360), Color(danger, 0.2 + progress * 0.4), 8.0 + progress * 18.0)
	else:
		draw_arc(arena_boss_target, 18.0 + progress * 42.0, 0.0, TAU, 32, Color(danger, 0.3 + progress * 0.45), 3.0)
		draw_line(center, arena_boss_target, Color(danger, 0.2 + progress * 0.45), 3.0)

func _draw_sixth_light_sanctum() -> void:
	var pulse := 0.5 + 0.5 * sin(ambient_clock * 1.4)
	draw_rect(Rect2(0, 48, 640, 312), Color("#0c1020"))
	for layer in range(6):
		var radius := 42.0 + float(layer) * 24.0 + pulse * 5.0
		draw_arc(Vector2(320, 170), radius, 0.0, TAU, 64, Color(0.55 + float(layer) * 0.035, 0.62, 0.88, 0.12 + pulse * 0.08), 2.0)
	for ray in range(18):
		var angle := TAU * float(ray) / 18.0 + ambient_clock * 0.035
		draw_line(Vector2(320,170)+Vector2(cos(angle),sin(angle))*30.0, Vector2(320,170)+Vector2(cos(angle),sin(angle))*(150.0+pulse*20.0), Color(0.66,0.75,1.0,0.12+pulse*0.08), 1.0)
	for light_index in range(6):
		var angle := ambient_clock * 0.18 + TAU * float(light_index) / 6.0
		var point := Vector2(320,170)+Vector2(cos(angle),sin(angle))*76.0
		draw_colored_polygon(PackedVector2Array([point+Vector2(0,-9),point+Vector2(6,0),point+Vector2(0,9),point+Vector2(-6,0)]), Color("#e8e2ff") if light_index == 5 else Color("#a6c4df"))
	draw_circle(Vector2(320,170),22.0+pulse*4.0,Color(0.78,0.83,1.0,0.16))
	draw_rect(Rect2(310,160,20,20),Color("#f6edc9"))
	draw_string(ThemeDB.fallback_font,Vector2(190,280),"THE SIXTH LIGHT SANCTUM",HORIZONTAL_ALIGNMENT_CENTER,260,15,Color("#e9e3ff"))
	draw_string(ThemeDB.fallback_font,Vector2(204,306),"THE LAST PAGE IS ONLY A DOOR",HORIZONTAL_ALIGNMENT_CENTER,232,9,Color("#aebbdc"))
	draw_rect(Rect2(20,274,40,52),Color("#39384e"))
	if inventory_manager.has_quest_flag("sixth_light_scene_seen"):
		var gate_pulse := 0.5 + 0.5 * sin(ambient_clock * 2.0)
		draw_rect(Rect2(568, 270, 48, 58), Color("#34304d"))
		draw_rect(Rect2(576, 276, 32, 52), Color("#74618f"))
		draw_rect(Rect2(582, 282, 20, 46), Color(0.52, 0.58, 0.86, 0.5 + gate_pulse * 0.4))
		draw_string(ThemeDB.fallback_font, Vector2(520, 260), "THREEFOLD TRIAL", HORIZONTAL_ALIGNMENT_CENTER, 144, 8, Color("#dcd7ff"))

func _draw_afterglow_boss() -> void:
	var sequence: Array = _ngplus_boss_sequence()
	var maximum := sequence.size()
	var progress := int(inventory_manager.puzzle_states.get("ngplus_boss_sequence", 0))
	var remaining := maxi(0, maximum - progress)
	var floors := [Color("#100e1b"), Color("#171122"), Color("#101a22")]
	draw_rect(Rect2(0, 48, 640, 312), floors[inventory_manager.new_game_plus_cycle() % 3])
	var pulse := sin(ngplus_boss_animation * (2.2 + float(boss_phase) * 0.65))
	for ring in range(4):
		var ring_radius := 44.0 + ring * 16.0 + pulse * (3.0 + float(boss_phase))
		var ring_color := Color(0.72, 0.59, 0.88, 0.32) if boss_phase == 1 else (Color(0.78, 0.47, 0.72, 0.38) if boss_phase == 2 else Color(0.95, 0.46, 0.59, 0.44))
		draw_arc(Vector2(320, 128), ring_radius, 0.0, TAU, 32, ring_color, 2.0)
	var completed := inventory_manager.has_quest_flag("ngplus_boss_complete")
	var boss_titles := ["ROOTKEEPER ECHO", "MIRROR MATRIARCH", "AFTERGLOW GUARDIAN"]
	var boss_title_color := Color("#b7d99a") if boss_phase == 1 else (Color("#c5e7f2") if boss_phase == 2 else Color("#f0d7b6"))
	draw_string(ThemeDB.fallback_font, Vector2(235, 62), boss_titles[clampi(boss_phase - 1, 0, 2)], HORIZONTAL_ALIGNMENT_CENTER, 170, 10, boss_title_color)
	var body := Color("#a65d79") if boss_attack_windup > 0.0 else Color("#57466a")
	if completed:
		body = Color("#d5c4ee").lerp(Color("#fff0c8"), guardian_transformation_time)
	var bob := sin(ngplus_boss_animation * (1.3 + float(boss_phase) * 0.18)) * (3.0 + float(boss_phase))
	if not completed:
		var mantle_spread := 26.0 + float(boss_phase) * 9.0 + absf(pulse) * 8.0
		for side_index in range(2):
			var side := -1.0 if side_index == 0 else 1.0
			draw_colored_polygon(PackedVector2Array([Vector2(320, 112 + bob), Vector2(320 + side * mantle_spread, 92 + bob), Vector2(320 + side * (mantle_spread + 24.0), 148 + bob), Vector2(320 + side * 16.0, 151 + bob)]), Color(0.35 + float(boss_phase) * 0.08, 0.23, 0.42, 0.52))
		if boss_phase >= 2:
			for mark in range(3):
				var mx := 300.0 + float(mark) * 20.0
				draw_rect(Rect2(mx, 64 + bob + sin(ngplus_boss_animation * 3.0 + mark) * 3.0, 5, 5), Color("#f08a9c"))
	if completed:
		var reveal := guardian_transformation_time
		for wing in range(2):
			var side := -1.0 if wing == 0 else 1.0
			draw_colored_polygon(PackedVector2Array([Vector2(320,112+bob),Vector2(320+side*(45+reveal*36),74-reveal*22),Vector2(320+side*(88+reveal*52),94+bob),Vector2(320+side*54,143+bob)]),Color(0.72,0.62,0.91,0.35+reveal*0.4))
			draw_line(Vector2(320,112+bob),Vector2(320+side*(88+reveal*52),94+bob),Color("#f1dcff"),2.0)
		for shard in range(5):
			var angle := ngplus_boss_animation*0.7+TAU*float(shard)/5.0
			var orbit := Vector2(320,116+bob)+Vector2(cos(angle),sin(angle))* (54.0+reveal*16.0)
			draw_colored_polygon(PackedVector2Array([orbit+Vector2(0,-6),orbit+Vector2(5,0),orbit+Vector2(0,6),orbit+Vector2(-5,0)]),Color("#ffe9b6"))
	draw_rect(Rect2(278, 90 + bob, 84, 62), body)
	if completed:
		draw_colored_polygon(PackedVector2Array([Vector2(292,86+bob),Vector2(302,61+bob),Vector2(312,78+bob),Vector2(320,52+bob),Vector2(328,78+bob),Vector2(338,61+bob),Vector2(348,86+bob)]),Color("#e7d5ff"))
		draw_line(Vector2(296,106+bob),Vector2(344,106+bob),Color("#fff0c8"),3.0)
	draw_rect(Rect2(290, 74 + bob, 60, 28), Color("#89739b"))
	draw_rect(Rect2(300, 86 + bob, 8, 6), Color("#f0d4a2"))
	draw_rect(Rect2(332, 86 + bob, 8, 6), Color("#f0d4a2"))
	draw_rect(Rect2(292, 150 + bob, 14, 28), body.darkened(0.2))
	draw_rect(Rect2(334, 150 + bob, 14, 28), body.darkened(0.2))
	if boss_atlas != null:
		var animation_row := 0
		if boss_attack_windup > 0.0:
			animation_row = 1
		elif boss_attack_flash > 0.0:
			animation_row = 2
		var boss_frame := posmod(int(ngplus_boss_animation * (8.0 if animation_row == 1 else 5.0)), 4)
		var boss_column := (clampi(boss_phase, 1, 3) - 1) * 4 + boss_frame
		var source := Rect2(boss_column * 48, animation_row * 48, 48, 48)
		draw_texture_rect_region(boss_atlas, Rect2(272, 70 + bob, 96, 96), source)
	if completed:
		draw_colored_polygon(PackedVector2Array([Vector2(292,86+bob),Vector2(302,61+bob),Vector2(312,78+bob),Vector2(320,52+bob),Vector2(328,78+bob),Vector2(338,61+bob),Vector2(348,86+bob)]),Color("#e7d5ff"))
		draw_line(Vector2(296,106+bob),Vector2(344,106+bob),Color("#fff0c8"),3.0)
	var points := [Vector2(200, 220), Vector2(320, 220), Vector2(440, 220)]
	for i in range(points.size()):
		var lit := progress > i
		draw_rect(Rect2(points[i] - Vector2(12, 12), Vector2(24, 24)), Color("#bca2d2") if lit else Color("#493b58"))
		draw_rect(Rect2(points[i] - Vector2(4, 4), Vector2(8, 8)), Color("#fff0ca"))
	if not inventory_manager.has_quest_flag("ngplus_boss_complete"):
		draw_string(ThemeDB.fallback_font, Vector2(252, 268), "GUARDIAN VITALITY  %d / %d" % [remaining, maximum], HORIZONTAL_ALIGNMENT_CENTER, 150.0, 9, Color("#f0c4d5"))
		for heart in range(maximum):
			draw_rect(Rect2(256 + heart * 19, 278, 15, 5), Color("#d78aa9") if heart < remaining else Color("#493342"))
	draw_string(ThemeDB.fallback_font, Vector2(238, 312), "HEART OF AFTERGLOW · %s" % ["STORY", "STANDARD", "ECLIPSE"][inventory_manager.difficulty_level()], HORIZONTAL_ALIGNMENT_CENTER, 164.0, 10, Color("#e2cde9"))
	draw_string(ThemeDB.fallback_font, Vector2(250, 334), "DODGE THE PHASE ATTACK · STRIKE THE LIT RUNE", HORIZONTAL_ALIGNMENT_CENTER, 170.0, 8, Color("#b8a8c9"))
	if inventory_manager.has_quest_flag("ending_cycle_secret"):
		draw_arc(Vector2(580, 300), 22.0 + sin(ambient_clock * 3.0) * 4.0, 0.0, TAU, 32, Color("#d8d0ff"), 2.0)
		draw_string(ThemeDB.fallback_font, Vector2(516, 266), "SIXTH LIGHT", HORIZONTAL_ALIGNMENT_CENTER, 128, 9, Color("#e8e2ff"))
func _draw_afterglow_chamber() -> void:
	_draw_pixel_light(Vector2(320, 180), Color("#c5b4e8"), 0.74 + 0.16 * sin(ambient_clock * 1.2), 50.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(288, 148, 64, 64), Rect2(0, 10 * 32, 32, 32))
	for i in range(18):
		var phase := ambient_clock * 0.22 + float(i) * TAU / 18.0
		var point := Vector2(320, 184) + Vector2(cos(phase), sin(phase)) * (44.0 + float(i % 4) * 18.0)
		draw_rect(Rect2(point, Vector2(2, 2)), Color("#d6c1e8"))

	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(16, 270, 48, 56), Rect2(32, 10 * 32, 32, 32))
	if bool(inventory_manager.puzzle_states.get("ngplus_active", false)):
		draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(576, 270, 48, 56), Rect2(0, 10 * 32, 32, 32))
	var trial_points := [Vector2(180, 145), Vector2(320, 145), Vector2(460, 145)]
	var trial_order := [2, 0, 1]
	var trial_progress := int(inventory_manager.puzzle_states.get("afterglow_trial_sequence", 0))
	for index in range(trial_points.size()):
		var lit := inventory_manager.has_quest_flag("afterglow_trial_echo") or trial_progress > trial_order.find(index)
		var color := Color("#d9c7ed") if lit else Color("#62536f")
		draw_rect(Rect2(trial_points[index] - Vector2(5, 5), Vector2(10, 10)), color)
		draw_rect(Rect2(trial_points[index] - Vector2(2, 2), Vector2(4, 4)), Color("#fff0ce"))
	draw_rect(Rect2(296, 242, 48, 10), Color("#3c3148"))
	draw_rect(Rect2(306, 234, 28, 8), Color("#7c648f"))
	if inventory_manager.has_quest_flag("afterglow_trial_bonds"):
		draw_rect(Rect2(316, 230, 8, 4), Color("#f1d9aa"))
	draw_string(ThemeDB.fallback_font, Vector2(250, 292), "AFTERGLOW", HORIZONTAL_ALIGNMENT_CENTER, 140.0, 11, Color("#e0cde9"))
	draw_string(ThemeDB.fallback_font, Vector2(245, 318), "A ROOM BEYOND THE LAST PAGE", HORIZONTAL_ALIGNMENT_CENTER, 150.0, 8, Color("#a99ab8"))

func _draw_unwritten_room() -> void:
	_draw_pixel_light(Vector2(320, 190), Color("#e0cba1"), 0.68 + 0.18 * sin(ambient_clock * 1.1), 46.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(288, 158, 64, 64), Rect2(0, 9 * 32, 32, 32))
	for i in range(5):
		var orbit := ambient_clock * 0.18 + float(i) * TAU / 5.0
		var point := Vector2(320, 188) + Vector2(cos(orbit), sin(orbit)) * (42.0 + float(i) * 11.0)
		draw_rect(Rect2(point.x - 2, point.y - 2, 5, 5), Color("#e8d6a8"))

	if inventory_manager.has_quest_flag("rootbound_ending_complete"):
		draw_string(ThemeDB.fallback_font, Vector2(250, 270), "THE END", HORIZONTAL_ALIGNMENT_CENTER, 140.0, 12, Color("#e9d9b5"))
		draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(556, 264, 56, 62), Rect2(32, 9 * 32, 32, 32))
		draw_string(ThemeDB.fallback_font, Vector2(548, 258), "AFTERGLOW", HORIZONTAL_ALIGNMENT_CENTER, 68.0, 7, Color("#d9c4e8"))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(16, 274, 44, 52), Rect2(32, 9 * 32, 32, 32))
	draw_string(ThemeDB.fallback_font, Vector2(246, 326), "THE UNWRITTEN ROOM", HORIZONTAL_ALIGNMENT_CENTER, 150.0, 9, Color("#d8d2c2"))

func _draw_secret_room() -> void:
	_draw_pixel_light(Vector2(320, 174), Color("#c4a4db"), 0.72 + 0.16 * sin(ambient_clock * 1.7), 48.0)
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(288, 140, 64, 64), Rect2(0, 2 * 32, 32, 32))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(564, 272, 56, 56), Rect2(32, 2 * 32, 32, 32))


func _draw_floor() -> void:
	var atlas_row: int = clampi(room_index, 0, 21)
	draw_rect(Rect2(Vector2.ZERO, ROOM_SIZE), Color("#0c0a13"))
	for y in range(48, 360, 32):
		for x in range(0, 640, 32):
			var tile_x: int = int(x / 32)
			var tile_y: int = int(y / 32)
			var pattern: int = posmod(tile_x * 3 + tile_y * 5 + atlas_row, 13)
			var tile_column: int = 1 if pattern == 2 or pattern == 8 else 0
			var source := Rect2(tile_column * 32, atlas_row * 32, 32, 32)
			draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, y, 32, 32), source)
			if pattern == 11:
				draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, y, 32, 32), Rect2(2 * 32, atlas_row * 32, 32, 32))
	if room_index == 21:
		for ring in range(5):
			draw_arc(Vector2(320, 205), 38.0 + float(ring) * 29.0, 0.0, TAU, 48, Color("#76668f", 0.12 + float(ring) * 0.025), 1.0)


func _draw_back_wall() -> void:
	var atlas_row: int = clampi(room_index, 0, 21)
	draw_rect(Rect2(0, 0, 640, 48), Color("#0a0811"))
	for y in range(0, 48, 32):
		for x in range(0, 640, 32):
			draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, y, 32, 32), Rect2(3 * 32, atlas_row * 32, 32, 32))
	draw_rect(Rect2(0, 48, 16, 312), Color("#100c17"))
	draw_rect(Rect2(624, 48, 16, 312), Color("#100c17"))
	for x in [80, 528]:
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, 0, 32, 32), Rect2(15 * 32, atlas_row * 32, 32, 32))


func _draw_archway() -> void:
	var atlas_row: int = clampi(room_index, 0, 21)
	draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(272, 16, 32, 32), Rect2(7 * 32, atlas_row * 32, 32, 32))
	draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(304, 0, 32, 32), Rect2(8 * 32, atlas_row * 32, 32, 32))
	draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(336, 16, 32, 32), Rect2(9 * 32, atlas_row * 32, 32, 32))
	draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(304, 16, 32, 32), Rect2(10 * 32, atlas_row * 32, 32, 32))


func _draw_pillars_and_roots() -> void:
	var atlas_row: int = clampi(room_index, 0, 21)
	for x in [32, 160, 448, 576]:
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, 48, 32, 32), Rect2(4 * 32, atlas_row * 32, 32, 32))
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, 80, 32, 32), Rect2(5 * 32, atlas_row * 32, 32, 32))
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, 112, 32, 32), Rect2(5 * 32, atlas_row * 32, 32, 32))
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(x, 144, 32, 32), Rect2(6 * 32, atlas_row * 32, 32, 32))


func _draw_props() -> void:
	var atlas_row: int = clampi(room_index, 0, 21)
	var plant_rooms: Array[int] = [1, 5, 11, 12, 15, 18]
	var crystal_rooms: Array[int] = [4, 16, 17, 19, 20]
	var altar_rooms: Array[int] = [0, 1, 7, 9, 14, 18, 20, 21]
	var left_column: int = 12 if plant_rooms.has(room_index) else (13 if crystal_rooms.has(room_index) else 14)
	var right_column: int = 13 if crystal_rooms.has(room_index) else (12 if plant_rooms.has(room_index) else 14)
	draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(48, 208, 48, 48), Rect2(left_column * 32, atlas_row * 32, 32, 32))
	draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(544, 208, 48, 48), Rect2(right_column * 32, atlas_row * 32, 32, 32))
	if altar_rooms.has(room_index):
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(288, 208, 64, 64), Rect2(11 * 32, atlas_row * 32, 32, 32))
	else:
		draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(288, 272, 32, 32), Rect2(15 * 32, atlas_row * 32, 32, 32))
	if room_index == 5 or room_index == 12 or room_index == 18:
		for root_x in [112, 144, 464, 496]:
			draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(root_x, 288, 32, 32), Rect2(12 * 32, atlas_row * 32, 32, 32))
	if room_index == 4 or room_index == 16 or room_index == 17 or room_index == 19:
		for shard_x in [176, 432]:
			draw_texture_rect_region(ENVIRONMENT_ATLAS, Rect2(shard_x, 272, 32, 32), Rect2(13 * 32, atlas_row * 32, 32, 32))

func _draw_room_details() -> void:
	var quality_profile: Dictionary = settings_manager.call("get_quality_profile")
	var glow_strength := float(quality_profile.get("glow_strength", 1.0))
	var row: int = clampi(room_index, 0, 21)
	var plant_frame: int = 2 + posmod(int(floor(ambient_clock * 3.2)), 2)
	var crystal_frame: int = 4 + posmod(int(floor(ambient_clock * 2.4)), 2)
	var torch_frame: int = 6 + posmod(int(floor(ambient_clock * 7.0)), 2)
	var crystal_tints: Array[Color] = [
		Color("#d7a17e"), Color("#a9c77b"), Color("#c4a4db"), Color("#d0a6dc"),
		Color("#91d8e1"), Color("#b6d59a"), Color("#b5a8e8"), Color("#f0d39a"),
		Color("#a8c8df"), Color("#c9b4df"), Color("#e6b29b"), Color("#b6d58d"),
		Color("#b7c8e8"), Color("#cdb5e4"), Color("#e5d09c"), Color("#b5d18c"),
		Color("#a9dce4"), Color("#d6a5d2"), Color("#c5d994"), Color("#b4dce8"),
		Color("#c5b4e8"), Color("#d0c4e0")
	]
	var crystal_tint: Color = crystal_tints[row]
	var torch_left := Vector2(136, 158)
	var torch_right := Vector2(504, 158)
	var crystal_left := Vector2(190, 286)
	var crystal_right := Vector2(450, 286)
	var flicker_left := 0.82 + 0.18 * sin(ambient_clock * 9.0 + float(row))
	var flicker_right := 0.84 + 0.16 * sin(ambient_clock * 8.1 + float(row) * 0.7)
	_draw_pixel_light(torch_left, Color("#f0a45f"), flicker_left * glow_strength, 30.0)
	_draw_pixel_light(torch_right, Color("#f0a45f"), flicker_right * glow_strength, 30.0)
	_draw_pixel_light(crystal_left, crystal_tint, (0.72 + 0.18 * sin(ambient_clock * 3.1)) * glow_strength, 25.0)
	_draw_pixel_light(crystal_right, crystal_tint, (0.70 + 0.20 * sin(ambient_clock * 2.7 + 1.2)) * glow_strength, 25.0)
	# Signature relics and wall ornaments unique to the room's atlas row.
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(68, 116, 48, 48), Rect2(0, row * 32, 32, 32))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(524, 116, 48, 48), Rect2(32, row * 32, 32, 32))
	# Two-stage foliage animation: the leaf clusters sway by switching crisp atlas frames.
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(84, 252, 48, 48), Rect2(plant_frame * 32, row * 32, 32, 32))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(508, 252, 48, 48), Rect2(plant_frame * 32, row * 32, 32, 32))
	# Crystal facets pulse between two hand-drawn frames; no filtered scaling.
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(166, 266, 44, 44), Rect2(crystal_frame * 32, row * 32, 32, 32))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(430, 266, 44, 44), Rect2(crystal_frame * 32, row * 32, 32, 32))
	# Wall sconces use alternating flame silhouettes, with separate pixel-light halos.
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(120, 142, 32, 32), Rect2(torch_frame * 32, row * 32, 32, 32))
	draw_texture_rect_region(ROOM_DETAIL_ATLAS, Rect2(488, 142, 32, 32), Rect2(torch_frame * 32, row * 32, 32, 32))
	# Slow motes drift through every chamber; deterministic positions avoid random flicker.
	for mote_index in range(18):
		if mote_index >= int(quality_profile.get("room_motes", 14)):
			continue
		var mote_x := fposmod(float(mote_index * 47 + row * 19) + ambient_clock * (2.0 + float(mote_index % 4)), 604.0) + 18.0
		var mote_y := 88.0 + fposmod(float(mote_index * 31 + row * 13) - ambient_clock * (3.0 + float(mote_index % 3)), 244.0)
		var mote_alpha := 0.20 + 0.18 * (0.5 + 0.5 * sin(ambient_clock * 2.0 + float(mote_index)))
		draw_rect(Rect2(mote_x, mote_y, 2, 2), Color(crystal_tint.r, crystal_tint.g, crystal_tint.b, mote_alpha))



func _draw_environmental_motion() -> void:
	# Bounded deterministic effects. Quality changes draw counts, never gameplay state.
	var quality_profile: Dictionary = settings_manager.call("get_quality_profile")
	var glow_strength := float(quality_profile.get("glow_strength", 1.0))
	var root_rooms: Array[int] = [1, 5, 8, 11, 12, 15, 18, 21]
	var mushroom_rooms: Array[int] = [2, 5, 7, 9, 11, 18, 20, 21]
	var reflection_rooms: Array[int] = [3, 4, 6, 12, 16, 19, 20]
	var waterfall_rooms: Array[int] = [4, 10, 12, 16, 19]
	var animation_tick := int(floor(ambient_clock * 6.0))
	for fog_index in range(4):
		if fog_index >= int(quality_profile.get("fog_layers", 3)):
			continue
		var fog_frame := posmod(animation_tick + fog_index * 2, 4)
		var fog_x := fposmod(float(fog_index * 211) + float(animation_tick / 2) * (1.0 + float(fog_index)), 760.0) - 60.0
		var fog_y := 292.0 + float(fog_index % 2) * 23.0 + float(fog_frame - 1) * 2.0
		var fog_alpha := (0.035 + float(fog_frame) * 0.006) * glow_strength
		draw_rect(Rect2(roundf(fog_x), fog_y, 150.0, 5.0), Color(0.60, 0.63, 0.78, fog_alpha))
		draw_rect(Rect2(roundf(fog_x) + 18.0, fog_y + 5.0, 94.0, 3.0), Color(0.60, 0.63, 0.78, fog_alpha * 0.7))
	for dust_index in range(14):
		if dust_index >= int(quality_profile.get("dust_motes", 8)):
			continue
		var dust_x := fposmod(float(dust_index * 83) + ambient_clock * (2.0 + float(dust_index % 3)), 600.0) + 20.0
		var dust_y := 104.0 + fposmod(float(dust_index * 47) - ambient_clock * (3.0 + float(dust_index % 2)), 205.0)
		var dust_alpha := (0.16 + 0.16 * (0.5 + 0.5 * sin(ambient_clock * 1.8 + float(dust_index)))) * glow_strength
		draw_rect(Rect2(roundf(dust_x), roundf(dust_y), 2.0, 2.0), Color("#d8c8a9") if dust_index % 3 == 0 else Color(0.68, 0.72, 0.83, dust_alpha))
	if root_rooms.has(room_index):
		for root_index in range(5):
			if root_index >= int(quality_profile.get("root_count", 4)):
				continue
			var root_frame := posmod(animation_tick + root_index + room_index, 4)
			var root_x := 54.0 + float(root_index) * 132.0
			var root_sway := float(root_frame - 1) * 2.0
			draw_line(Vector2(root_x, 48.0), Vector2(root_x + root_sway, 92.0), Color("#394a3d", 0.82), 4.0)
			draw_line(Vector2(root_x + root_sway, 88.0), Vector2(root_x + root_sway + 7.0, 112.0), Color("#65744d", 0.76), 2.0)
			draw_rect(Rect2(root_x + root_sway + 4.0, 106.0, 4.0, 3.0), Color("#8d9560", 0.78))
	if mushroom_rooms.has(room_index):
		for mushroom_index in range(5):
			if mushroom_index >= int(quality_profile.get("mushroom_count", 4)):
				continue
			var mushroom_frame := posmod(animation_tick + mushroom_index * 2 + room_index, 4)
			var mushroom_x := 50.0 + float(mushroom_index) * 132.0
			var mushroom_y := 306.0 + float(mushroom_index % 2) * 12.0
			var cap_lift := float(mushroom_frame / 2)
			var mushroom_glow := (0.52 + float(mushroom_frame) * 0.09) * glow_strength
			draw_rect(Rect2(mushroom_x + 3.0, mushroom_y, 3.0, 8.0), Color("#b9b69a", 0.82))
			draw_rect(Rect2(mushroom_x - float(mushroom_frame % 2), mushroom_y - 3.0 - cap_lift, 9.0 + float(mushroom_frame % 2), 4.0), Color(0.47, 0.78, 0.64, mushroom_glow))
			draw_rect(Rect2(mushroom_x + 2.0, mushroom_y - 4.0 - cap_lift, 2.0, 2.0), Color("#d8f3c4", (0.55 + float(mushroom_frame) * 0.10) * glow_strength))
			_draw_pixel_light(Vector2(mushroom_x + 4.0, mushroom_y), Color("#8bd5b2"), (0.18 + float(mushroom_frame) * 0.05) * glow_strength, 12.0)
	if waterfall_rooms.has(room_index):
		for fall_index in range(2):
			if fall_index >= int(quality_profile.get("waterfall_count", 2)):
				continue
			var water_frame := posmod(animation_tick + fall_index * 2 + room_index, 4)
			var fall_x := 42.0 + float(fall_index) * 556.0
			draw_rect(Rect2(fall_x, 78.0, 5.0, 172.0), Color(0.31, 0.57, 0.68, 0.12 * glow_strength))
			draw_rect(Rect2(fall_x + 2.0, 78.0, 2.0, 172.0), Color(0.60, 0.80, 0.84, (0.16 + float(water_frame) * 0.025) * glow_strength))
			for drop_index in range(6):
				if drop_index >= int(quality_profile.get("drops_per_waterfall", 4)):
					continue
				var drop_frame := posmod(water_frame + drop_index, 4)
				var drop_y := 82.0 + float(posmod(drop_frame * 41 + drop_index * 17, 164))
				var drop_x := fall_x + float((drop_index + water_frame) % 2) * 2.0
				draw_rect(Rect2(drop_x, drop_y, 2.0, 5.0 + float(drop_frame % 2) * 2.0), Color(0.72, 0.88, 0.91, (0.40 + float(water_frame) * 0.035) * glow_strength))
			draw_rect(Rect2(fall_x - 5.0, 247.0, 14.0, 2.0), Color(0.52, 0.78, 0.82, (0.18 + float(water_frame) * 0.025) * glow_strength))
	if reflection_rooms.has(room_index):
		var reflection_y := 322.0
		for reflection_index in range(9):
			if reflection_index >= int(quality_profile.get("reflection_count", 7)):
				continue
			var reflection_frame := posmod(animation_tick + reflection_index + room_index, 4)
			var reflection_x := 42.0 + float(reflection_index) * 68.0
			var reflection_shift := float(reflection_frame - 1) * 2.0
			var reflection_width := 10.0 + float(reflection_index % 3) * 5.0
			draw_rect(Rect2(reflection_x + reflection_shift, reflection_y + float(reflection_index % 2) * 4.0, reflection_width, 1.0), Color(0.57, 0.76, 0.84, (0.13 + float(reflection_frame) * 0.025) * glow_strength))
			draw_rect(Rect2(reflection_x - reflection_shift, reflection_y + 8.0 + float(reflection_index % 3) * 3.0, reflection_width * 0.6, 1.0), Color(0.70, 0.78, 0.89, (0.08 + float(reflection_frame) * 0.015) * glow_strength))

func _draw_pixel_light(center: Vector2, tint: Color, strength: float, radius: float) -> void:
	var power := clampf(strength, 0.0, 1.2)
	# Stepped rectangular light pools preserve the hard-edged pixel-art language.
	draw_rect(Rect2(center.x - radius, center.y - radius, radius * 2.0, radius * 2.0), Color(tint.r, tint.g, tint.b, 0.025 * power))
	draw_rect(Rect2(center.x - radius * 0.68, center.y - radius * 0.68, radius * 1.36, radius * 1.36), Color(tint.r, tint.g, tint.b, 0.045 * power))
	draw_rect(Rect2(center.x - radius * 0.38, center.y - radius * 0.38, radius * 0.76, radius * 0.76), Color(tint.r, tint.g, tint.b, 0.075 * power))
	draw_rect(Rect2(center.x - 4.0, center.y - 4.0, 8.0, 8.0), Color(tint.r, tint.g, tint.b, 0.11 * power))


func _draw_runes() -> void:
	for index in range(2):
		var point: Vector2 = [Vector2(128, 218), Vector2(512, 226)][index]
		_draw_interactive_sprite(0, point, Vector2(28, 30), inventory_manager.secret_unlocked, float(index))
func _draw_second_room() -> void:
	# Room 1 now uses its dedicated atlas pillars and floor; no placeholder bars remain.
	return
