extends Camera2D

@export var speed: float = 0.1
@export var pan_range: Vector2 = Vector2(180.0, 100.0)
@export var map_center: Vector2 = Vector2(576.0, 328.0)

var _time: float = 0.0

func _ready() -> void:
	position = map_center

func _process(delta: float) -> void:
	_time += delta * speed
	var target := Vector2(
		map_center.x + sin(_time) * pan_range.x,
		map_center.y + sin(_time * 1.5) * pan_range.y
	)
	# Keep the pixel-art map aligned to viewport pixels while panning.
	position = Vector2(
		roundf(target.x * zoom.x) / zoom.x,
		roundf(target.y * zoom.y) / zoom.y
	)
