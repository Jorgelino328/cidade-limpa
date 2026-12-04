class_name TrashItem extends Area2D

@export var trash_type : TrashTypes.Type

var draggable = false
var in_trashcan = false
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
			if in_trashcan:
				if body_ref.trash_type == trash_type:
					body_ref.emit_signal("correct_trash",trash_type)
				else:
					body_ref.emit_signal("incorrect_trash",trash_type)
				queue_free()


func _on_mouse_entered() -> void:
	if not MouseState.is_dragging:
		draggable = true
		scale = scale*Vector2(1.05, 1.05)


func _on_mouse_exited() -> void:
	if not MouseState.is_dragging:
		draggable = false
		scale = scale/Vector2(1.05, 1.05)
