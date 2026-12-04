class_name TrashCan extends Area2D

enum Type {PLASTIC,PAPER,GLASS,METAL,ORGANIC}

@export var trash_type : Type


func _on_area_entered(area: Area2D) -> void:
	if area is TrashItem:
		if area.trash_type == trash_type:
			area.body_ref = self
			area.is_droppable = true
