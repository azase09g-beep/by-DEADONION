extends Node

const MIX_RATE := 22050.0
var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var phase := 0.0
var note_phase := 0.0
var elapsed := 0.0
var cue_time := 0.0
var cue_frequency := 440.0
var cue_level := 0.0
var random_seed := 7919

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
		_:
			cue_frequency = 330.0
			cue_level = 0.10
			cue_time = 0.12

func _process(delta: float) -> void:
	if playback == null:
		return
	elapsed += delta
	cue_time = maxf(0.0, cue_time - delta)
	var frames := playback.get_frames_available()
	for i in range(frames):
		var drone := sin(phase) * 0.035 + sin(phase * 0.503) * 0.022
		var slow_note := sin(note_phase) * 0.012
		var cue := sin(phase * cue_frequency / 110.0) * cue_level * (cue_time / 0.35)
		var rain := sin(phase * 7.13 + sin(phase * 0.017)) * 0.003
		var sample := clampf(drone + slow_note + cue + rain, -0.3, 0.3)
		playback.push_frame(Vector2(sample, sample * 0.97))
		phase += TAU * 55.0 / MIX_RATE
		note_phase += TAU * (82.4 if int(elapsed / 8.0) % 2 == 0 else 73.4) / MIX_RATE
