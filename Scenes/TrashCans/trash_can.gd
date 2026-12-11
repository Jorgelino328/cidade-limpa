class_name TrashCan extends Area2D

@onready var sprite = $BinSprite

@export var trash_type : TrashTypes.Type

signal correct_trash(trash_type)
signal incorrect_trash(trash_type)

func _ready() -> void:
	## ORGANIC = 0, NONRECYCLABLE = 1, METAL = 2,
	## GLASS = 3, PLASTIC = 4, PAPER = 5
	sprite.frame = (trash_type*2)+1
	add_to_group("trash_cans")
	correct_trash.connect(_on_correct_trash)
	incorrect_trash.connect(_on_incorrect_trash)


func _on_correct_trash(_type) -> void:
	GameState.add_influence(GameState.CORRECT_POINTS)


func _on_incorrect_trash(_type) -> void:
	GameState.add_influence(-GameState.WRONG_POINTS)


func _on_area_entered(area: Area2D) -> void:
	if area is TrashItem:
		sprite.frame -= 1 
		area.body_ref = self
		area.in_trashcan = true
		

func _on_area_exited(area: Area2D) -> void:
	if area is TrashItem:
		sprite.frame += 1 
		area.in_trashcan = false
