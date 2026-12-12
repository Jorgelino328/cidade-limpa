extends Node2D

@export var initial_trash: int = 30

@onready var lanes: Node = $MapaCidade/calcadas/NPCSpawns
@onready var trash_zone: Node = $TrashZone
@onready var canvas: CanvasLayer = $CanvasLayer

const GAME_OVER_PATH := "res://Scenes/Menus/derrota.tscn"
const GAME_WIN_PATH := "res://Scenes/Menus/vitoria.tscn"
const POPUP_MESSAGE := preload("res://Scenes/UI/Message.tscn")
const MAX_TRASH := 100

var _influence_message_shown := false


func _ready() -> void:
	GameState.started.connect(scatter_trash)
	GameState.influence_changed.connect(_on_influence_changed)
	GameState.victory.connect(_on_victory)
	GameState.game_over.connect(_on_game_over)
	show_msg(" Use Z e X para controlar o zoom do mapa! ")
	GameState.start()


func _process(_delta: float) -> void:
	if not GameState.playing:
		return

	var trash_count := 0
	for trash in get_tree().get_nodes_in_group("trash"):
		if not trash.is_queued_for_deletion():
			trash_count += 1

	if trash_count >= MAX_TRASH:
		GameState.trigger_game_over()
	else:
		GameState.check_victory(trash_count)


func scatter_trash() -> void:
	var paths: Array[Node] = lanes.get_children()
	for _i in initial_trash:
		var path: Path2D = paths.pick_random()
		var spot := path.curve.sample_baked(randf() * path.curve.get_baked_length())
		var trash := TrashFactory.random_item()
		trash_zone.add_child(trash)
		trash.global_position = path.to_global(spot) + Vector2(randf_range(-3, 3), randf_range(-3, 3))


func _on_influence_changed(value: float) -> void:
	if value > 5.0 and not _influence_message_shown:
		_influence_message_shown = true
		show_msg(" Os moradores estão aprendendo a reciclar com você! ")


func _on_victory() -> void:
	AudioManager.play_win_game()
	Transition.change_scene(GAME_WIN_PATH)


func _on_game_over() -> void:
	AudioManager.play_lose_game()
	Transition.change_scene(GAME_OVER_PATH)


func show_msg(msg: String) -> void:
	var msg_inst = POPUP_MESSAGE.instantiate()
	msg_inst.msg = msg
	canvas.add_child(msg_inst)
