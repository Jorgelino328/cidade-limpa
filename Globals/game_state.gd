extends Node

signal started
signal influence_changed(value)
signal victory
signal game_over

const MIN_INFLUENCE := -50.0
const MAX_INFLUENCE := 100.0

const CORRECT_POINTS := 4.0
const WRONG_POINTS := 4.0
const NPC_POINTS := 1.0

var influence := 0.0
var playing := false


func start() -> void:
	influence = 0.0
	playing = true
	influence_changed.emit(influence)
	started.emit()


func add_influence(amount: float) -> void:
	if not playing:
		return
	influence = clampf(influence + amount, MIN_INFLUENCE, MAX_INFLUENCE)
	influence_changed.emit(influence)
	if influence <= MIN_INFLUENCE:
		trigger_game_over()


func check_victory(trash_count: int) -> void:
	if not playing or influence < MAX_INFLUENCE or trash_count > 0:
		return
	playing = false
	victory.emit()


func trigger_game_over() -> void:
	if not playing:
		return
	playing = false
	game_over.emit()

