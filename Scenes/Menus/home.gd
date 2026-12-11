extends Control

const MAIN_SCENE_PATH := "res://Scenes/Main/main.tscn"

func _on_jogar_pressed() -> void:
	Transition.change_scene(MAIN_SCENE_PATH)

func _on_sair_pressed() -> void:
	get_tree().quit()
