extends Node

const MUSIC_STREAM: AudioStreamOggVorbis = preload("res://Assets/Audio/Relaxing.ogg")
const BUTTON_SELECT: AudioStream = preload("res://Assets/Audio/Custom/button_select.ogg")
const CORRECT_TRASH: AudioStream = preload("res://Assets/Audio/Custom/correct_trash.ogg")
const WRONG_TRASH: AudioStream = preload("res://Assets/Audio/Custom/wrong_trash.ogg")
const LOSE_GAME: AudioStream = preload("res://Assets/Audio/Custom/lose_game.ogg")
const WIN_GAME: AudioStream = preload("res://Assets/Audio/Custom/win_game.ogg")
const PICKUP_TRASH: AudioStream = preload("res://Assets/Audio/Custom/pickup_trash.ogg")

const MUSIC_FADE_SECONDS := 3.0
const MUSIC_SILENCE_SECONDS := 2.0

var _music_player: AudioStreamPlayer
var _music_cycle_timer: Timer
var _music_length := 0.0
var _music_fade_duration := 0.0


func _ready() -> void:
	var music_stream := MUSIC_STREAM.duplicate() as AudioStreamOggVorbis
	music_stream.loop = false
	_music_length = music_stream.get_length()
	if _music_length <= 0.0:
		push_error("Relaxing.ogg has no playable duration.")
		return
	_music_fade_duration = minf(MUSIC_FADE_SECONDS, _music_length * 0.25)

	_music_player = AudioStreamPlayer.new()
	_music_player.stream = music_stream
	add_child(_music_player)

	_music_cycle_timer = Timer.new()
	_music_cycle_timer.one_shot = true
	_music_cycle_timer.timeout.connect(_fade_out_music)
	add_child(_music_cycle_timer)

	_start_music_cycle()


func _start_music_cycle() -> void:
	_music_player.volume_db = -80.0
	_music_player.play()
	var fade_in := create_tween()
	fade_in.tween_method(_set_music_volume.bind(_music_player), 0.0, 1.0, _music_fade_duration)
	_music_cycle_timer.start(_music_length - _music_fade_duration)


func _fade_out_music() -> void:
	var fade_out := create_tween()
	fade_out.tween_method(_set_music_volume.bind(_music_player), 1.0, 0.0, _music_fade_duration)
	await fade_out.finished
	_music_player.stop()
	await get_tree().create_timer(MUSIC_SILENCE_SECONDS).timeout
	_start_music_cycle()


func _set_music_volume(progress: float, player: AudioStreamPlayer) -> void:
	player.volume_db = linear_to_db(maxf(progress, 0.0001))


func play_button_select() -> AudioStreamPlayer:
	return _play_sfx(BUTTON_SELECT)


func play_correct_trash() -> void:
	_play_sfx(CORRECT_TRASH)


func play_wrong_trash() -> void:
	_play_sfx(WRONG_TRASH)


func play_win_game() -> void:
	_play_sfx(WIN_GAME)


func play_lose_game() -> void:
	_play_sfx(LOSE_GAME)


func play_pickup_trash() -> void:
	_play_sfx(PICKUP_TRASH)


func _play_sfx(stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
	return player
