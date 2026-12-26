extends Node

const MIX_RATE := 22050.0
const THEME_ROOTS := [55.0, 61.7, 49.0, 110.0, 73.4, 98.0]
const THEME_FIFTHS := [82.4, 92.5, 73.4, 164.8, 110.0, 146.8]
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
	var next_theme := clampi(room_id, 0, THEME_ROOTS.size() - 1)
	if next_theme != theme_room:
		previous_theme_room = theme_room
		theme_room = next_theme
		theme_blend = 0.0

func play_sfx(kind: String) -> void:
	match kind:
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
		_:
			cue_frequency = 330.0
			cue_level = 0.10
			cue_time = 0.12

func _process(delta: float) -> void:
	if playback == null:
		return
	elapsed += delta
	cue_time = maxf(0.0, cue_time - delta)
	theme_blend = minf(1.0, theme_blend + delta * 0.7)
	var blend := 1.0 - pow(1.0 - theme_blend, 2.0)
	var frames := playback.get_frames_available()
	for i in range(frames):
		var root_hz := lerpf(THEME_ROOTS[previous_theme_room], THEME_ROOTS[theme_room], blend)
		var fifth_hz := lerpf(THEME_FIFTHS[previous_theme_room], THEME_FIFTHS[theme_room], blend)
		var melodic_hz := root_hz * (2.0 if int(elapsed / 6.0) % 2 == 0 else 1.5)
		var drone := sin(phase * root_hz / 55.0) * 0.032 + sin(phase * fifth_hz / 55.0) * 0.016
		var slow_note := sin(note_phase) * 0.009 + sin(phase * melodic_hz / 55.0) * 0.006
		var cue := sin(phase * cue_frequency / 110.0) * cue_level * (cue_time / 0.52)
		var rain := sin(phase * 7.13 + sin(phase * 0.017)) * (0.006 if theme_room == 4 else 0.002)
		var glass_tone := sin(phase * 2.73) * 0.004 if theme_room == 3 or theme_room == 5 else 0.0
		var root_hum := sin(phase * 0.41) * 0.005 if theme_room == 1 else 0.0
		var sample := clampf(drone + slow_note + cue + rain + glass_tone + root_hum, -0.3, 0.3)
		playback.push_frame(Vector2(sample, sample * 0.97))
		phase += TAU * 55.0 / MIX_RATE
		note_phase += TAU * (fifth_hz if int(elapsed / 8.0) % 2 == 0 else root_hz * 1.5) / MIX_RATE
