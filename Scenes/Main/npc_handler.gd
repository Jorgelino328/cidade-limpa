extends Node2D

@onready var npc = preload("res://Scenes/NPC/npc.tscn")

@export var npc_amount : int = 12 # Max of 70 unique sprites
@export var spawner_node : Node2D

var npcs : Array = []
var _available_coords: Array[Vector2] = []

func _ready() -> void:
	reset_sprite_pool()
	for n in npc_amount:
		add_npc()
	GameState.influence_changed.connect(_on_influence_changed)


func add_npc() -> void:
	var npc_inst = npc.instantiate()
	var spawn_point = spawner_node.get_children().pick_random()
	spawn_point.add_child(npc_inst)
	npc_inst.get_child(0).frame_coords = get_sprite()
	npcs.append(npc_inst)


func _on_influence_changed(value: float) -> void:
	var good_step = GameState.MAX_INFLUENCE / npcs.size()
	var bad_step = -GameState.MIN_INFLUENCE / (npcs.size() / 2)
	set_group(NPC.State.GOOD, int(maxf(value, 0.0) / good_step))
	set_group(NPC.State.BAD, int(maxf(-value, 0.0) / bad_step))


func set_group(state: NPC.State, wanted: int) -> void:
	var current = npcs.filter(func(n): return n.state == state)
	while current.size() < wanted:
		var neutral = npcs.filter(func(n): return n.state == NPC.State.NEUTRAL)
		if neutral.is_empty():
			break
		var n = neutral.pick_random()
		n.set_state(state)
		current.append(n)
	while current.size() > wanted:
		var n = current.pick_random()
		n.set_state(NPC.State.NEUTRAL)
		current.erase(n)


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
