extends Node

const MIX_RATE := 22050.0
const THEME_ROOTS := [55.0, 61.7, 49.0, 110.0, 73.4, 98.0, 65.4, 43.65, 46.25, 36.71, 58.27, 82.41, 92.5, 41.2, 130.81, 73.42, 103.83, 55.0, 65.41, 77.78, 51.91, 58.27, 69.30, 46.25]
const THEME_FIFTHS := [82.4, 92.5, 73.4, 164.8, 110.0, 146.8, 98.0, 65.4, 69.3, 55.0, 87.31, 123.47, 138.59, 61.74, 196.0, 110.0, 155.56, 82.41, 98.0, 116.54, 77.78, 87.31, 103.83, 69.30]
const THEME_THIRDS := [65.4, 73.4, 58.3, 130.8, 87.3, 123.5, 77.8, 55.0, 55.0, 46.25, 69.3, 98.0, 110.0, 49.0, 164.81, 87.31, 123.47, 65.41, 82.41, 92.5, 69.3, 73.42, 82.41, 61.74]
const THEME_MOTIFS := [
	[0, 7, 12, 7],
	[0, 3, 7, 10],
	[0, 5, 12, 5],
	[0, 7, 10, 14],
	[0, 2, 7, 9],
	[0, 5, 9, 12],
	[0, 4, 11, 7],
	[0, 3, 10, 15],
	[0, 7, 3, 10],
	[0, 5, 2, 9],
	[0, 2, 5, 9],
	[0, 7, 12, 5],
	[0, 3, 8, 10],
	[0, 5, 11, 14],
	[0, 7, 12, 19],
	[0, 3, 7, 10],
	[0, 2, 6, 9],
	[0, 5, 8, 12],
	[0, 7, 11, 14],
	[0, 2, 6, 11],
	[0, 5, 9, 16],
	[0, 3, 7, 14],
	[0, 6, 10, 13],
	[0, 2, 9, 15]
]
var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var phase := 0.0
var note_phase := 0.0
var elapsed := 0.0
var cue_time := 0.0
var cue_frequency := 440.0
var cue_level := 0.0
var theme_room := 0
var previous_theme_room := 0
var theme_blend := 1.0
var secret_harmony_enabled := false
var final_harmony_enabled := false
var ending_harmony_enabled := false
var ending_variant := "dawn"
var ending_scene_phase := 0
var finisher_theme_id := -1
var finisher_theme_time := 0.0
var finisher_theme_clock := 0.0
var gallery_theme_id := -1
var gallery_theme_clock := 0.0

func _ready() -> void:
	var generator := AudioStreamGenerator.new()
	generator.mix_rate = MIX_RATE
	generator.buffer_length = 0.35
	player = AudioStreamPlayer.new()
	player.stream = generator
	player.volume_db = -19.0
	add_child(player)
	player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback

func set_room_theme(room_id: int) -> void:
	var mapped_room := room_id + 3 if room_id >= 18 and room_id <= 20 else room_id
	var next_theme := clampi(mapped_room, 0, THEME_ROOTS.size() - 1)
	if next_theme != theme_room:
		previous_theme_room = theme_room
		theme_room = next_theme
		theme_blend = 0.0

func set_secret_harmony(enabled: bool) -> void:
	secret_harmony_enabled = enabled

func set_final_harmony(enabled: bool) -> void:
	final_harmony_enabled = enabled

func set_ending_harmony(enabled: bool) -> void:
	ending_harmony_enabled = enabled

func set_ending_variant(variant: String) -> void:
	ending_variant = variant if variant in ["dawn", "release", "secret"] else "dawn"


var guardian_ascension_enabled := false
var sixth_light_enabled := false

func set_guardian_ascension(enabled: bool) -> void:
	guardian_ascension_enabled = enabled

func set_sixth_light(enabled: bool) -> void:
	sixth_light_enabled = enabled

func set_ending_scene_phase(phase_index: int) -> void:
	ending_scene_phase = clampi(phase_index, 0, 6)

func play_scene_transition(from_room: int, to_room: int) -> void:
	if from_room >= 7 and to_room >= 7 and from_room != to_room:
		play_sfx("afterglow_transition" if to_room >= 10 else "memory_transition")

func play_boss_finisher(boss_index: int) -> void:
	finisher_theme_id = clampi(boss_index, 0, 2)
	finisher_theme_time = 7.2
	finisher_theme_clock = 0.0
	cue_frequency = [587.33, 783.99, 523.25][finisher_theme_id]
	cue_level = 0.24
	cue_time = 1.8

func play_secret_gallery_theme(ending_id: int) -> void:
	gallery_theme_id = clampi(ending_id, 0, 4)
	gallery_theme_clock = 0.0
	var opening_notes := [523.25, 783.99, 261.63, 659.25, 174.61]
	cue_frequency = opening_notes[gallery_theme_id]
	cue_level = 0.16
	cue_time = 1.8

func stop_secret_gallery_theme() -> void:
	gallery_theme_id = -1
	gallery_theme_clock = 0.0

func play_sfx(kind: String) -> void:
	match kind:
		"boss_gate":
			cue_frequency = 220.0
			cue_level = 0.20
			cue_time = 2.2
		"boss_strike":
			cue_frequency = 130.81
			cue_level = 0.18
			cue_time = 0.48
		"crownroot_roar":
			cue_frequency = 73.42
			cue_level = 0.23
			cue_time = 0.82
		"glass_chime":
			cue_frequency = 987.77
			cue_level = 0.17
			cue_time = 0.62
		"nullstar_pulse":
			cue_frequency = 55.0
			cue_level = 0.24
			cue_time = 1.05
		"secret_root_awakening":
			cue_frequency = 65.41
			cue_level = 0.23
			cue_time = 3.8
		"secret_glass_awakening":
			cue_frequency = 1174.7
			cue_level = 0.18
			cue_time = 3.4
		"secret_null_awakening":
			cue_frequency = 41.2
			cue_level = 0.25
			cue_time = 4.2
		"secret_root_ending":
			cue_frequency = 523.25
			cue_level = 0.24
			cue_time = 4.6
		"secret_glass_ending":
			cue_frequency = 1567.98
			cue_level = 0.20
			cue_time = 4.1
		"secret_null_ending":
			cue_frequency = 261.63
			cue_level = 0.24
			cue_time = 5.0
		"boss_victory":
			cue_frequency = 783.99
			cue_level = 0.22
			cue_time = 2.6
		"finisher_impact":
			cue_frequency = 92.5
			cue_level = 0.25
			cue_time = 0.62
		"finisher_shatter":
			cue_frequency = 1318.5
			cue_level = 0.18
			cue_time = 0.78
		"finisher_release":
			cue_frequency = 659.25
			cue_level = 0.22
			cue_time = 1.35
		"guardian_ascension":
			cue_frequency = 174.61
			cue_level = 0.24
			cue_time = 5.8
		"sixth_light":
			cue_frequency = 1567.98
			cue_level = 0.22
			cue_time = 4.2
		"rare_relic":
			cue_frequency = 1174.7
			cue_level = 0.20
			cue_time = 1.65
		"bestiary_discovery":
			cue_frequency = 1046.5
			cue_level = 0.18
			cue_time = 0.72
		"bestiary_lore":
			cue_frequency = 1567.98
			cue_level = 0.19
			cue_time = 1.05
		"bestiary_achievement":
			cue_frequency = 1046.5
			cue_level = 0.22
			cue_time = 1.35
		"bestiary_gallery_open":
			cue_frequency = 740.0
			cue_level = 0.20
			cue_time = 1.10
		"bestiary_gallery_secret":
			cue_frequency = 1661.2
			cue_level = 0.24
			cue_time = 1.55
		"bestiary_trophy":
			cue_frequency = 1318.5
			cue_level = 0.23
			cue_time = 1.45
		"bestiary_museum_common":
			cue_frequency = 523.25
			cue_level = 0.14
			cue_time = 0.72
		"bestiary_museum_boss":
			cue_frequency = 392.0
			cue_level = 0.18
			cue_time = 0.88
		"bestiary_museum_secret":
			cue_frequency = 987.77
			cue_level = 0.18
			cue_time = 1.18
		"bestiary_museum_crown":
			cue_frequency = 1567.98
			cue_level = 0.22
			cue_time = 1.42
		"bell":
			cue_frequency = 660.0
			cue_level = 0.22
			cue_time = 0.34
		"mirror":
			cue_frequency = 520.0
			cue_level = 0.16
			cue_time = 0.24
		"whisper":
			cue_frequency = 180.0
			cue_level = 0.09
			cue_time = 0.18
		"secret":
			cue_frequency = 880.0
			cue_level = 0.16
			cue_time = 0.52
		"pickup":
			cue_frequency = 420.0
			cue_level = 0.10
			cue_time = 0.14
		"root_ward":
			cue_frequency = 146.8
			cue_level = 0.14
			cue_time = 0.62
		"moth_echo":
			cue_frequency = 587.3
			cue_level = 0.11
			cue_time = 0.48
		"chorus":
			cue_frequency = 392.0
			cue_level = 0.18
			cue_time = 0.90
		"secret_chime":
			cue_frequency = 1046.5
			cue_level = 0.13
			cue_time = 0.72
		"glass_chorus":
			cue_frequency = 1318.5
			cue_level = 0.16
			cue_time = 1.05
		"fivefold":
			cue_frequency = 659.3
			cue_level = 0.14
			cue_time = 0.82
		"star_echo":
			cue_frequency = 987.8
			cue_level = 0.13
			cue_time = 0.92
		"final_chord":
			cue_frequency = 1174.7
			cue_level = 0.18
			cue_time = 1.35
		"keeper_wake":
			cue_frequency = 392.0
			cue_level = 0.17
			cue_time = 1.8
		"ending":
			cue_frequency = 523.25
			cue_level = 0.20
			cue_time = 2.4
		"ending_release":
			cue_frequency = 392.0
			cue_level = 0.18
			cue_time = 2.8
		"ending_secret":
			cue_frequency = 783.99
			cue_level = 0.19
			cue_time = 3.2
		"memory_reveal":
			cue_frequency = 1046.5
			cue_level = 0.14
			cue_time = 1.15
		"memory_transition":
			cue_frequency = 261.63
			cue_level = 0.12
			cue_time = 1.1
		"afterglow_transition":
			cue_frequency = 349.23
			cue_level = 0.15
			cue_time = 1.7
		_:
			cue_frequency = 330.0
			cue_level = 0.10
			cue_time = 0.12

func _process(delta: float) -> void:
	if playback == null:
		return
	elapsed += delta
	cue_time = maxf(0.0, cue_time - delta)
	finisher_theme_time = maxf(0.0, finisher_theme_time - delta)
	if finisher_theme_time > 0.0:
		finisher_theme_clock += delta
	if gallery_theme_id >= 0:
		gallery_theme_clock += delta
	theme_blend = minf(1.0, theme_blend + delta * 0.7)
	var blend := 1.0 - pow(1.0 - theme_blend, 2.0)
	var frames := playback.get_frames_available()
	for i in range(frames):
		var root_hz := lerpf(THEME_ROOTS[previous_theme_room], THEME_ROOTS[theme_room], blend)
		var fifth_hz := lerpf(THEME_FIFTHS[previous_theme_room], THEME_FIFTHS[theme_room], blend)
		var third_hz := lerpf(THEME_THIRDS[previous_theme_room], THEME_THIRDS[theme_room], blend)
		var melodic_hz := root_hz * (2.0 if int(elapsed / 6.0) % 2 == 0 else 1.5)
		var drone := sin(phase * root_hz / 55.0) * 0.032 + sin(phase * fifth_hz / 55.0) * 0.016
		var slow_note := sin(note_phase) * 0.009 + sin(phase * melodic_hz / 55.0) * 0.006
		var third_harmony := sin(phase * third_hz / 55.0 + sin(note_phase * 0.25)) * 0.004
		var motif_step: int = int(elapsed * 0.24) % 4
		var motif_steps: Array = THEME_MOTIFS[theme_room]
		var motif_frequency: float = root_hz * pow(2.0, float(motif_steps[motif_step]) / 12.0)
		var motif_phase: float = fposmod(elapsed * 0.24, 1.0)
		var motif_envelope: float = sin(motif_phase * PI)
		var motif_tone: float = sin(phase * motif_frequency / 55.0) * 0.003 * motif_envelope
		var cue := sin(phase * cue_frequency / 110.0) * cue_level * minf(1.0, cue_time / 0.18)
		var rain := sin(phase * 7.13 + sin(phase * 0.017)) * (0.006 if theme_room == 4 else 0.002)
		var glass_tone := sin(phase * 2.73) * 0.004 if theme_room == 3 or theme_room == 5 else 0.0
		var root_hum := sin(phase * 0.41) * 0.005 if theme_room == 1 else 0.0
		var room_motif := 0.0
		match theme_room:
			0:
				room_motif = sin(phase * 0.19) * 0.003
			1:
				room_motif = sin(phase * 0.31 + sin(phase * 0.03)) * 0.003
			2:
				room_motif = sin(phase * 1.17) * 0.002
			3:
				room_motif = sin(note_phase * 1.5) * 0.003
			4:
				room_motif = sin(phase * 0.73 + sin(phase * 0.011)) * 0.003
			5:
				room_motif = (sin(note_phase * 0.5) + sin(note_phase * 0.75)) * 0.0025
			6:
				room_motif = (sin(note_phase * 0.375) + sin(note_phase * 0.625)) * 0.0028
			7:
				room_motif = (sin(note_phase * 0.25) + sin(note_phase * 0.375) + sin(note_phase * 0.625)) * 0.0032
			8:
				room_motif = (sin(note_phase * 0.31) + sin(note_phase * 0.47)) * 0.0035
			9:
				room_motif = (sin(note_phase * 0.2) + sin(note_phase * 0.3) + sin(note_phase * 0.5)) * 0.0038
			10:
				room_motif = (sin(note_phase * 0.22) + sin(note_phase * 0.34) + sin(note_phase * 0.56) + sin(note_phase * 0.82)) * 0.0041
		var hollow_harmony := (sin(phase * 2.41) * 0.0025 + sin(phase * 3.17) * 0.0018) if secret_harmony_enabled and theme_room == 5 else 0.0
		var final_harmony := (sin(phase * 1.37) * 0.0028 + sin(phase * 2.09) * 0.0022 + sin(phase * 3.71) * 0.0015) if final_harmony_enabled and theme_room == 7 else 0.0
		var keeper_harmony := (sin(phase * 1.73) * 0.0026 + sin(phase * 2.67) * 0.0019) if final_harmony_enabled and theme_room == 8 else 0.0
		var ending_harmony := (sin(phase * 1.11) * 0.0032 + sin(phase * 1.67) * 0.0027 + sin(phase * 2.23) * 0.0018) if ending_harmony_enabled and theme_room == 9 else 0.0
		var variant_harmony := 0.0
		if ending_harmony_enabled and theme_room == 9:
			match ending_variant:
				"release":
					variant_harmony = sin(phase * 0.83) * 0.0026 + sin(phase * 1.24) * 0.0017
				"secret":
					variant_harmony = sin(phase * 1.91) * 0.0030 + sin(phase * 2.87) * 0.0022 + sin(phase * 4.13) * 0.0012
		var secret_vow_tone := sin(phase * 1.57) * 0.0017 if ending_variant == "secret" and theme_room == 8 else 0.0
		var cinematic_harmony := 0.0
		if ending_scene_phase > 0:
			var scene_root: float = [1.0, 1.25, 1.5, 1.75, 2.0, 2.5, 3.0][clampi(ending_scene_phase, 0, 6)]
			var ending_scale := 1.0 if ending_variant == "dawn" else (1.18 if ending_variant == "release" else 1.42)
			cinematic_harmony = sin(phase * scene_root * ending_scale) * 0.0022 + sin(phase * scene_root * ending_scale * 1.5) * 0.0013
		var arena_tone := 0.0
		if theme_room >= 15 and theme_room <= 17:
			var arena_root: float = float(THEME_ROOTS[theme_room])
			var arena_fifth: float = float(THEME_FIFTHS[theme_room])
			arena_tone = sin(note_phase * 0.31) * 0.006 + sin(phase * arena_root / 55.0) * 0.008 + sin(phase * arena_fifth / 55.0) * 0.004
		var afterglow_tone := (sin(note_phase * 0.18) + sin(note_phase * 0.27)) * 0.003 if theme_room == 10 else 0.0
		var guardian_ascension_tone := (sin(phase * 0.37) * 0.009 + sin(phase * 0.56) * 0.006 + sin(phase * 0.83) * 0.003) if guardian_ascension_enabled else 0.0
		var sixth_light_chord := (sin(note_phase * 0.5) * 0.005 + sin(note_phase * 0.75) * 0.0035 + sin(note_phase * 1.25) * 0.0025) if sixth_light_enabled and theme_room == 14 else 0.0
		var finisher_music := 0.0
		if finisher_theme_time > 0.0 and finisher_theme_id >= 0:
			var finisher_roots := [73.42, 103.83, 55.0]
			var finisher_patterns: Array = [[0, 7, 12, 19, 12, 7, 5, 12, 19, 24, 19, 12, 7, 5, 12, 24], [0, 3, 7, 14, 10, 7, 3, 10, 14, 17, 14, 10, 7, 3, 10, 17], [0, 5, 12, 17, 24, 17, 12, 5, 12, 17, 24, 29, 24, 17, 12, 24]]
			var finisher_step := clampi(int(finisher_theme_clock * (16.0 / 7.2)), 0, 15)
			var finisher_root: float = finisher_roots[finisher_theme_id]
			var finisher_note: float = finisher_root * pow(2.0, float(finisher_patterns[finisher_theme_id][finisher_step]) / 12.0)
			var finisher_beat := fposmod(finisher_theme_clock * (16.0 / 7.2), 1.0)
			var finisher_envelope := sin(finisher_beat * PI) * minf(1.0, finisher_theme_time / 1.4)
			finisher_music = sin(phase * finisher_root / 55.0) * 0.018 + sin(phase * finisher_note / 55.0) * 0.012 * finisher_envelope
			finisher_music += sin(phase * finisher_note * 2.0 / 55.0) * 0.004 * finisher_envelope
			var finisher_impact := 0.008 if finisher_step in [0, 4, 8, 12, 15] else 0.0
			finisher_music += sin(phase * finisher_note * 4.0 / 55.0) * finisher_impact * (1.0 - finisher_beat) * minf(1.0, finisher_theme_time / 1.4)
			if finisher_theme_id == 0:
				finisher_music += sin(note_phase * 0.5) * 0.009 * finisher_envelope
			elif finisher_theme_id == 1:
				finisher_music += sin(phase * finisher_note / 55.0 + sin(phase * 0.03) * 0.8) * 0.008 * finisher_envelope
			else:
				finisher_music += sin(phase * finisher_root * 0.5 / 55.0) * 0.012 * (1.0 - finisher_beat) * minf(1.0, finisher_theme_time / 1.4)
		var gallery_music := 0.0
		if gallery_theme_id >= 0:
			var gallery_roots := [73.42, 103.83, 55.0, 65.41, 46.25]
			var gallery_patterns: Array = [[0, 7, 12, 19, 17, 12, 7, 5], [0, 3, 7, 14, 17, 14, 10, 7], [0, 5, 12, 17, 24, 19, 12, 5], [0, 7, 14, 19, 24, 19, 26, 31], [0, 2, 9, 14, 21, 19, 14, 7]]
			var gallery_root: float = gallery_roots[gallery_theme_id]
			var gallery_step := posmod(int(gallery_theme_clock * 1.6), 8)
			var gallery_note: float = gallery_root * pow(2.0, float(gallery_patterns[gallery_theme_id][gallery_step]) / 12.0)
			var gallery_beat := fposmod(gallery_theme_clock * 1.6, 1.0)
			var gallery_envelope := sin(gallery_beat * PI) * minf(1.0, gallery_theme_clock / 1.1)
			gallery_music = sin(phase * gallery_root / 55.0) * 0.012 + sin(phase * gallery_note / 55.0) * 0.010 * gallery_envelope
			match gallery_theme_id:
				0:
					gallery_music += sin(note_phase * 0.5) * 0.008 + sin(phase * gallery_note * 2.0 / 55.0) * 0.003 * gallery_envelope
				1:
					gallery_music += sin(phase * gallery_note / 55.0 + sin(phase * 0.025) * 0.65) * 0.008 * gallery_envelope
				2:
					gallery_music += sin(phase * gallery_root * 0.5 / 55.0) * 0.010 * (1.0 - gallery_beat)
				3:
					gallery_music += sin(phase * gallery_note * 2.0 / 55.0) * 0.006 * gallery_envelope + sin(phase * gallery_note * 3.0 / 55.0) * 0.0025 * gallery_envelope
				4:
					gallery_music += sin(phase * gallery_root * 0.5 / 55.0) * 0.009 * (1.0 - gallery_beat) + sin(phase * gallery_note * 3.0 / 55.0) * 0.004 * gallery_envelope + sin(note_phase * 0.25) * 0.003
		var sample := clampf(drone + slow_note + third_harmony + motif_tone + cue + rain + glass_tone + root_hum + room_motif + hollow_harmony + final_harmony + keeper_harmony + ending_harmony + variant_harmony + secret_vow_tone + cinematic_harmony + afterglow_tone + guardian_ascension_tone + sixth_light_chord + arena_tone + finisher_music + gallery_music, -0.3, 0.3)
		playback.push_frame(Vector2(sample, sample * 0.97))
		phase += TAU * 55.0 / MIX_RATE
		note_phase += TAU * (fifth_hz if int(elapsed / 8.0) % 2 == 0 else root_hz * 1.5) / MIX_RATE
