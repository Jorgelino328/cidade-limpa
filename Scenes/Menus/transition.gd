extends CanvasLayer

@onready var color_rect: ColorRect = $ColorRect
var _is_transitioning: bool = false

func change_scene(target_scene: String, duration: float = 0.4) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true

	# Fade to black
	var fade_out := create_tween()
	fade_out.tween_property(color_rect, "modulate:a", 1.0, duration)
	await fade_out.finished

	# Swap the scene
	get_tree().change_scene_to_file(target_scene)

	# Fade back in
	var fade_in := create_tween()
	fade_in.tween_property(color_rect, "modulate:a", 0.0, duration)
	await fade_in.finished

	_is_transitioning = false
