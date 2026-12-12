class_name TrashCan extends Area2D

@onready var sprite = $BinSprite

@export var trash_type : TrashTypes.Type

signal correct_trash(trash_type)
signal incorrect_trash(trash_type)

var _trash_inside: Array[TrashItem] = []
var _closed_frame: int

func _ready() -> void:
	## ORGANIC = 0, NONRECYCLABLE = 1, METAL = 2,
	## GLASS = 3, PLASTIC = 4, PAPER = 5
	_closed_frame = (trash_type * 2) + 1
	sprite.frame = _closed_frame
	add_to_group("trash_cans")
	correct_trash.connect(_on_correct_trash)
	incorrect_trash.connect(_on_incorrect_trash)


func _on_correct_trash(_type) -> void:
	AudioManager.play_correct_trash()
	GameState.add_influence(GameState.CORRECT_POINTS)


func _on_incorrect_trash(_type) -> void:
	AudioManager.play_wrong_trash()
	GameState.add_influence(-GameState.WRONG_POINTS)


func remove_trash(item: TrashItem) -> void:
	_trash_inside.erase(item)
	item.in_trashcan = false
	if item.body_ref == self:
		item.body_ref = null
	_update_sprite()


func _on_area_entered(area: Area2D) -> void:
	if area is TrashItem:
		if _trash_inside.has(area):
			return
		_trash_inside.append(area)
		area.body_ref = self
		area.in_trashcan = true
		_update_sprite()
		

func _on_area_exited(area: Area2D) -> void:
	if area is TrashItem:
		remove_trash(area)


func _update_sprite() -> void:
	sprite.frame = _closed_frame - 1 if not _trash_inside.is_empty() else _closed_frame
