class_name NPC extends PathFollow2D

enum State {NEUTRAL, GOOD, BAD}
enum Task {NONE, TO_TRASH, TO_BIN, RETURN}

const MISSION_SPEED := 60.0
const OUTLINE_SHADER = preload("res://Scenes/NPC/silhouette.gdshader")
const WALK_SOUNDS = [
	preload("res://Assets/Audio/Custom/walk1.ogg"),
	preload("res://Assets/Audio/Custom/walk2.ogg"),
]
const COLORS := {
	State.NEUTRAL: Color(1.0, 0.25, 0.25),
	State.GOOD: Color(0.25, 0.9, 0.3),
	State.BAD: Color(0.7, 0.2, 0.9),
}

@onready var sprite: Sprite2D = $NPCSprite
@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var spawner := $NPCSprite/TrashSpawner
@onready var walk_sound: AudioStreamPlayer2D = $WalkSound
@onready var walk_timer: Timer = $WalkSoundTimer

var speed = 10
var state := State.NEUTRAL
var task := Task.NONE
var target: TrashItem
var bin: TrashCan
var outlines: Array[Sprite2D] = []
var outline_material := ShaderMaterial.new()

var _prev_x: float
var _walk_sound_index := 0


func _ready() -> void:
	speed = randf_range(8,15)
	_prev_x = global_position.x
	spawner.litter.connect(_on_litter)
	walk_timer.timeout.connect(_on_walk_sound_timeout)
	anim.animation_finished.connect(_on_animation_finished)
	anim.play("walk")
	walk_timer.start()
	make_outline()
	set_state(State.NEUTRAL)


func make_outline() -> void:
	outline_material.shader = OUTLINE_SHADER
	for dir in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var o := Sprite2D.new()
		o.texture = sprite.texture
		o.hframes = sprite.hframes
		o.vframes = sprite.vframes
		o.position = dir
		o.show_behind_parent = true
		o.material = outline_material
		sprite.add_child(o)
		outlines.append(o)


func set_state(new_state: State) -> void:
	state = new_state
	outline_material.set_shader_parameter("color", COLORS[state])
	if state == State.NEUTRAL and (task == Task.TO_TRASH or task == Task.TO_BIN):
		drop_task()


func busy() -> bool:
	return task != Task.NONE


func _process(delta):
	for o in outlines:
		o.frame_coords = sprite.frame_coords
		o.flip_h = sprite.flip_h

	match task:
		Task.NONE:
			walk(delta)
			look_for_trash()
		Task.TO_TRASH:
			go_to_trash(delta)
		Task.TO_BIN:
			go_to_bin(delta)
		Task.RETURN:
			go_back(delta)


func walk(delta: float) -> void:
	self.progress += (speed * delta)

	var dx := global_position.x - _prev_x
	if dx < -0.05:
		sprite.flip_h = true
	elif dx > 0.05:
		sprite.flip_h = false

	_prev_x = global_position.x


func look_for_trash() -> void:
	if state == State.NEUTRAL or not GameState.playing:
		return
	var best: TrashItem = null
	var best_dist := INF
	for t in get_tree().get_nodes_in_group("trash"):
		if t.claimed or t.dragging:
			continue
		var d = sprite.global_position.distance_to(t.global_position)
		if d < best_dist:
			best = t
			best_dist = d
	if best:
		target = best
		target.claimed = true
		task = Task.TO_TRASH
		anim.stop()
		walk_timer.stop()


func go_to_trash(delta: float) -> void:
	if not is_instance_valid(target) or target.dragging:
		drop_task()
		return
	if move_to(target.global_position, delta):
		target.carrier = sprite
		target.monitorable = false
		target.input_pickable = false
		bin = pick_bin()
		task = Task.TO_BIN


func go_to_bin(delta: float) -> void:
	if not is_instance_valid(target):
		task = Task.RETURN
		return
	if move_to(bin.global_position, delta):
		if bin.trash_type == target.trash_type:
			AudioManager.play_correct_trash()
			GameState.add_influence(GameState.NPC_POINTS)
		else:
			AudioManager.play_wrong_trash()
			GameState.add_influence(-GameState.NPC_POINTS)
		bin.remove_trash(target)
		target.queue_free()
		task = Task.RETURN


func go_back(delta: float) -> void:
	if move_to(global_position, delta):
		sprite.position = Vector2.ZERO
		task = Task.NONE
		_prev_x = global_position.x
		anim.play("walk")
		walk_timer.start()


func pick_bin() -> TrashCan:
	var bins = get_tree().get_nodes_in_group("trash_cans")
	var options = bins.filter(func(b): return (b.trash_type == target.trash_type) == (state == State.GOOD))
	return options.pick_random()


func drop_task() -> void:
	if is_instance_valid(target):
		target.claimed = false
		target.carrier = null
		target.monitorable = true
		target.input_pickable = true
	task = Task.RETURN


func move_to(point: Vector2, delta: float) -> bool:
	var dir := point - sprite.global_position
	if absf(dir.x) > 0.05:
		sprite.flip_h = dir.x < 0
	sprite.global_position = sprite.global_position.move_toward(point, MISSION_SPEED * delta)
	return sprite.global_position.distance_to(point) < 1.0


func _on_litter():
	walk_timer.stop()
	anim.play("litter")
	anim.queue("walk")


func _on_walk_sound_timeout() -> void:
	walk_sound.stream = WALK_SOUNDS[_walk_sound_index]
	walk_sound.play()
	_walk_sound_index = (_walk_sound_index + 1) % WALK_SOUNDS.size()


func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == "litter" and task == Task.NONE:
		walk_timer.start()
