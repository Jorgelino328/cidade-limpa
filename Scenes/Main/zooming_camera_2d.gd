extends Camera2D

const MIN_ZOOM := Vector2(1.2, 1.2)
const MAX_ZOOM := Vector2(6.0, 6.0)
const ZOOM_STEP_PER_SEC := 3.5
const ZOOM_SMOOTHING := 12.0
const START_ZOOM := Vector2(2.5, 2.5)
const START_POSITION := Vector2(744, 292)
const EDGE_MARGIN := 70.0
const EDGE_SPEED := 450.0

var _target_zoom: Vector2
var _prev_mouse_screen: Vector2
var _is_dragging := false

func _ready() -> void:
	_target_zoom = START_ZOOM.clamp(MIN_ZOOM, MAX_ZOOM)
	zoom = _target_zoom
	position = START_POSITION
	_clamp_to_limits()

func _process(delta: float) -> void:
	handle_dragging()
	handle_edge_scroll(delta)
	handle_zoom(delta)

func handle_dragging() -> void:
	var mouse_screen := get_viewport().get_mouse_position()
	var panning: bool = Input.is_action_pressed("middle_mouse_click") \
		or (Input.is_action_pressed("left_mouse_click") and not MouseState.is_dragging)

	if panning and _is_dragging:
		position -= (mouse_screen - _prev_mouse_screen) / zoom
		_clamp_to_limits()

	_is_dragging = panning
	_prev_mouse_screen = mouse_screen

func handle_edge_scroll(delta: float) -> void:
	if not MouseState.is_dragging:
		return
	var view := get_viewport_rect().size
	var mouse := get_viewport().get_mouse_position()
	var dir := Vector2.ZERO
	dir.x = clampf((EDGE_MARGIN - mouse.x) / EDGE_MARGIN, 0.0, 1.0) \
		- clampf((mouse.x - (view.x - EDGE_MARGIN)) / EDGE_MARGIN, 0.0, 1.0)
	dir.y = clampf((EDGE_MARGIN - mouse.y) / EDGE_MARGIN, 0.0, 1.0) \
		- clampf((mouse.y - (view.y - EDGE_MARGIN)) / EDGE_MARGIN, 0.0, 1.0)
	if dir != Vector2.ZERO:
		position -= dir * EDGE_SPEED * delta / zoom
		_clamp_to_limits()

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
