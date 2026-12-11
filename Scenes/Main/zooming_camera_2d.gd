extends Camera2D

const MIN_ZOOM := Vector2(1.2, 1.2)
const MAX_ZOOM := Vector2(6.0, 6.0)
const ZOOM_STEP_PER_SEC := 3.5
const ZOOM_SMOOTHING := 12.0

var _target_zoom: Vector2
var _prev_mouse_screen: Vector2
var _is_dragging := false

func _ready() -> void:
	_target_zoom = zoom.clamp(MIN_ZOOM, MAX_ZOOM)
	zoom = _target_zoom
	_clamp_to_limits()

func _process(delta: float) -> void:
	handle_dragging()
	handle_zoom(delta)

func handle_dragging() -> void:
	var mouse_screen := get_viewport().get_mouse_position()

	if Input.is_action_just_pressed("middle_mouse_click"):
		_prev_mouse_screen = mouse_screen
		_is_dragging = true
		return

	if Input.is_action_just_released("middle_mouse_click"):
		_is_dragging = false
		return

	if _is_dragging and Input.is_action_pressed("middle_mouse_click"):
		var delta_screen := mouse_screen - _prev_mouse_screen
		position -= delta_screen / zoom
		_clamp_to_limits()

	_prev_mouse_screen = mouse_screen

func handle_zoom(delta: float):
	var zoom_dir := 0.0
	if Input.is_action_pressed("zoom_in"):
		zoom_dir += 1.0
	if Input.is_action_pressed("zoom_out"):
		zoom_dir -= 1.0

	if zoom_dir != 0.0:
		var delta_zoom := Vector2.ONE * (zoom_dir * ZOOM_STEP_PER_SEC * delta)
		_target_zoom = (_target_zoom + delta_zoom).clamp(MIN_ZOOM, MAX_ZOOM)

	if not zoom.is_equal_approx(_target_zoom):
		zoom = zoom.lerp(_target_zoom, 1.0 - exp(-ZOOM_SMOOTHING * delta))
		_clamp_to_limits()

func _clamp_to_limits() -> void:
	var half_view := (get_viewport_rect().size / zoom) * 0.5

	var min_x := float(limit_left) + half_view.x
	var max_x := float(limit_right) - half_view.x
	var min_y := float(limit_top) + half_view.y
	var max_y := float(limit_bottom) - half_view.y

	# If zoomed out wider than the limits on an axis, center within those limits
	if min_x > max_x:
		position.x = (limit_left + limit_right) * 0.5
	else:
		position.x = clampf(position.x, min_x, max_x)

	if min_y > max_y:
		position.y = (limit_top + limit_bottom) * 0.5
	else:
		position.y = clampf(position.y, min_y, max_y)
