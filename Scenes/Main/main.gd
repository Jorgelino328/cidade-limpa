extends Node2D

@onready var trashcans = $MapaCidade/praca/Lixeiras
@onready var trash_zone = $TrashZone
@onready var npc_handler = $NPCHandler
@onready var canvas = $CanvasLayer

const GAME_OVER_PATH = "res://Scenes/Menus/derrota.tscn"
const GAME_WIN_PATH = "res://Scenes/Menus/vitoria.tscn"
var popup_msg = preload("res://Scenes/UI/Message.tscn")

var influence = 0
var msg_shown = false
var clean_mode = false
var npc_list : Array = []

func _ready() -> void:
	npc_handler.populate_map.connect(_on_populate_map)
	for t in trashcans.get_children():
		t.correct_trash.connect(_on_correct_trash)
		t.incorrect_trash.connect(_on_incorrect_trash)
	show_msg(" Use Z e X para controlar o zoom do mapa! ")

func _process(delta: float) -> void:
	if influence > 5 and trash_zone.get_child_count() == 0:
		Transition.change_scene(GAME_WIN_PATH)
	if trash_zone.get_child_count() > 100:
		Transition.change_scene(GAME_OVER_PATH)

func _on_populate_map(npc):
	npc_list.append(npc)

func update_influence():
	for n in npc_list:
		n.update_influence(influence)

func _on_correct_trash(trash_type):
	influence += 1
	if influence > 5 and !msg_shown:
		show_msg(" Os moradores estão aprendendo a reciclar com você! ")
		msg_shown = true
		
	update_influence()
	
func _on_incorrect_trash(trash_type):
	influence -= 1
	update_influence()

func show_msg(msg):
	var msg_inst = popup_msg.instantiate()
	msg_inst.msg = msg
	canvas.add_child(msg_inst)
