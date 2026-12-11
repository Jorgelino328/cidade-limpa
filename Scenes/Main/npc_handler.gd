extends Node2D

@onready var npc = preload("res://Scenes/NPC/npc.tscn")

@export var npc_amount : int = 10 # Max of 70 unique sprites
@export var spawner_node : Node2D

var _available_coords: Array[Vector2] = []

signal populate_map

func _ready() -> void:
	reset_sprite_pool()
	call_deferred("_spawn_npcs")

func _spawn_npcs() -> void:
	for n in npc_amount:
		var npc_inst = npc.instantiate()
		var spwn_max = spawner_node.get_child_count()
		var rand_child = randi_range(0, spwn_max - 1)
		var spawn_point = spawner_node.get_child(rand_child)
		spawn_point.add_child(npc_inst)
		npc_inst.get_child(0).frame_coords = get_sprite()
		populate_map.emit(npc_inst)
	
func get_sprite() -> Vector2:
	if _available_coords.is_empty():
		push_warning("All sprites in the pool have been used; resetting pool.")
		reset_sprite_pool()
	return _available_coords.pop_back()

func reset_sprite_pool() -> void:
	_available_coords.clear()
	for y in range(8):
		var max_x := 8 if y < 5 else 7
		for x in range(max_x + 1):
			_available_coords.append(Vector2(x, y))
	_available_coords.shuffle()
