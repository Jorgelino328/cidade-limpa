class_name TrashItem extends Area2D

enum Type {PLASTIC,PAPER,GLASS,METAL,ORGANIC}

@export var trash_type : Type

var draggable = false
var is_droppable = false
var body_ref
var offset : Vector2
var initialPos : Vector2

func _process(delta: float) -> void:
	if draggable:
		if Input.is_action_just_pressed("left_mouse_click"):
			initialPos = global_position
			offset = get_global_mouse_position() - global_position
			MouseState.is_dragging = true
		if Input.is_action_pressed("left_mouse_click"):
			global_position = get_global_mouse_position()
		elif Input.is_action_just_released("left_mouse_click"):
			MouseState.is_dragging = false
			var tween = get_tree().create_tween()
			if is_droppable:
				tween.tween_property(self,"position",body_ref.position,0.2).set_ease(Tween.EASE_OUT)
				queue_free()
			else:
				tween.tween_property(self,"global_position",initialPos,0.2).set_ease(Tween.EASE_OUT)


func _on_mouse_entered() -> void:
	if not MouseState.is_dragging:
		draggable = true
		scale = scale*Vector2(1.05, 1.05)


func _on_mouse_exited() -> void:
	if not MouseState.is_dragging:
		draggable = false
		scale = scale/Vector2(1.05, 1.05)
