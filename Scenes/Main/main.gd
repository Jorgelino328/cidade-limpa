extends Node2D

@export var initial_trash : int = 30

@onready var lanes: Node = $MapaCidade/praca/NPCSpawns


func _ready() -> void:
	GameState.started.connect(scatter_trash)


# espalha o lixo do dia pelas calçadas
func scatter_trash() -> void:
	var paths = lanes.get_children()
	for i in initial_trash:
		var path: Path2D = paths.pick_random()
		var spot = path.curve.sample_baked(randf() * path.curve.get_baked_length())
		var trash = TrashFactory.random_item()
		add_child(trash)
		trash.global_position = path.to_global(spot) + Vector2(randf_range(-3, 3), randf_range(-3, 3))
