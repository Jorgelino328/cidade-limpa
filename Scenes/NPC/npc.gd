extends PathFollow2D

@onready var sprite := $NPCSprite 
@onready var anim := $AnimationPlayer
@export var speed = 10

var _prev_x: float

func _ready() -> void:
	_prev_x = global_position.x
	anim.play("walk")
	
	
func _process(delta):
	self.progress += (speed * delta)
		
	var dx := global_position.x - _prev_x
	if dx < -0.05:
		sprite.flip_h = true
	elif dx > 0.05:
		sprite.flip_h = false
		
	_prev_x = global_position.x
