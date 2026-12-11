extends PathFollow2D

@onready var sprite := $NPCSprite 
@onready var anim := $AnimationPlayer
@onready var spawner := $NPCSprite/TrashSpawner
var speed = 10
var _prev_x: float

func _ready() -> void:
	speed = randf_range(8,15)
	_prev_x = global_position.x
	spawner.litter.connect(_on_litter)
	anim.play("walk")
	
	
func _process(delta):
	self.progress += (speed * delta)
		
	var dx := global_position.x - _prev_x
	if dx < -0.05:
		sprite.flip_h = true
	elif dx > 0.05:
		sprite.flip_h = false
		
	_prev_x = global_position.x
	
func _on_litter():
	anim.play("litter")
	anim.queue("walk")
	
func update_influence(influence):
	if influence < 5:
		var new_timer = clamp(influence+5,5,10)
		spawner.timer_update(new_timer)
	else:
		spawner.cleaning_mode = true
