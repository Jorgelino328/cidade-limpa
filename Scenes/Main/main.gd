extends Node2D

@onready var trashcans = $MapaCidade/praca/Lixeiras
@onready var trash_zone = $TrashZone
@onready var npc_handler = $NPCHandler

var influence = 0
var msg_shown = false
var clean_mode = false
var npc_list : Array = []

func _ready() -> void:
	npc_handler.populate_map.connect(_on_populate_map)
	for t in trashcans.get_children():
		t.correct_trash.connect(_on_correct_trash)
		t.incorrect_trash.connect(_on_incorrect_trash)

func _process(delta: float) -> void:
	if influence > 5 and trash_zone.get_child_count() == 0:
		print("Você Ganhou!")

func _on_populate_map(npc):
	npc_list.append(npc)

func update_influence():
	for n in npc_list:
		n.update_influence(influence)

func _on_correct_trash(trash_type):
	influence += 1
	if influence > 5 and !msg_shown:
		print("The NPCs are learning from you")
	update_influence()
	
func _on_incorrect_trash(trash_type):
	influence -= 1
	update_influence()
