extends Control

const MAIN_SCENE_PATH := "res://Scenes/Main/main.tscn"

func _on_jogar_pressed() -> void:
	AudioManager.play_button_select()
	Transition.change_scene(MAIN_SCENE_PATH)

func _on_sair_pressed() -> void:
	var player := AudioManager.play_button_select()
	await player.finished
	get_tree().quit()
