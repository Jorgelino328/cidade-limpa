extends MarginContainer

@onready var anim = $FadeAnim
@onready var label = $MarginContainer/Label
@onready var timer = $DisplayTimer
@export var msg : String

func _ready() -> void:
	label.text = msg
	anim.play("fade_in")
	timer.start()

func _on_timer_timeout() -> void:
	anim.play("fade_out")


func _on_fade_anim_animation_finished(anim_name: StringName) -> void:
	if anim_name == "fade_out":
		queue_free()
