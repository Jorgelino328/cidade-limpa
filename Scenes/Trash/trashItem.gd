class_name TrashItem extends Area2D

const LITTER_SCALE := 0.3

@export var trash_type : TrashTypes.Type

var dragging = false
var claimed = false
var carrier : Node2D
var hovered = false
var in_trashcan = false
var body_ref
var base_scale : Vector2


func _enter_tree() -> void:
	add_to_group("trash")


# funciona com mouse e com toque (o toque vira clique do mouse)
func _input_event(_viewport: Viewport, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if not MouseState.is_dragging and carrier == null:
			dragging = true
			MouseState.is_dragging = true
			z_index = 10
			AudioManager.play_pickup_trash()
			global_position = get_global_mouse_position()
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if dragging:
		global_position = get_global_mouse_position()
	elif carrier:
		global_position = carrier.global_position + Vector2(0, -9)


func _input(event: InputEvent) -> void:
	if dragging and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		drop()


func drop() -> void:
	dragging = false
	MouseState.is_dragging = false
	z_index = 0
	if in_trashcan and is_instance_valid(body_ref):
		if body_ref.trash_type == trash_type:
			body_ref.emit_signal("correct_trash", trash_type)
		else:
			body_ref.emit_signal("incorrect_trash", trash_type)
		body_ref.remove_trash(self)
		queue_free()
	elif hovered:
		scale = base_scale
		hovered = false


func _on_mouse_entered() -> void:
	if not MouseState.is_dragging:
		base_scale = scale
		scale = base_scale * 1.05
		hovered = true


func _on_mouse_exited() -> void:
	if hovered and not dragging:
		scale = base_scale
		hovered = false
