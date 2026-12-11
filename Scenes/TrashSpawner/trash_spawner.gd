extends Node2D

@onready var timer: Timer = $SpawnTimer

signal litter

func _ready() -> void:
	timer.start(randf_range(10.0, 18.0))


func _on_spawn_timer_timeout() -> void:
	timer.wait_time = randf_range(10.0, 18.0)
	var npc: NPC = get_parent().get_parent()
	if not GameState.playing or npc.state != NPC.State.NEUTRAL or npc.busy():
		return
	litter.emit()
	var trash = TrashFactory.random_item()
	get_tree().current_scene.add_child(trash)
	trash.global_position = get_parent().global_position
