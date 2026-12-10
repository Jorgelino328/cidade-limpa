extends Area2D

@onready var spawn_shape: CollisionShape2D = $CollisionShape2D
@onready var rectangle := spawn_shape.shape as RectangleShape2D
@onready var half_size := rectangle.size * 0.5

@onready var trash_1  = load("res://Scenes/Trash/Glass/BeerBottle/beer_bottle.tscn") 
@onready var trash_2  = load("res://Scenes/Trash/Glass/GlassBottle/glass_bottle.tscn") 
@onready var trash_3  = load("res://Scenes/Trash/Glass/Jar/jar.tscn") 
@onready var trash_4  = load("res://Scenes/Trash/Metal/SodaCan/soda_can.tscn") 
@onready var trash_5  = load("res://Scenes/Trash/Metal/TinCan/tin_can.tscn") 
@onready var trash_6  = load("res://Scenes/Trash/Metal/TunaCan/tuna_can.tscn") 
@onready var trash_7  = load("res://Scenes/Trash/Paper/CardboardBox/cardboard_box.tscn") 
@onready var trash_8  = load("res://Scenes/Trash/Paper/Newspaper/newspaper.tscn") 
@onready var trash_9  = load("res://Scenes/Trash/Paper/PaperBag/paper_bag.tscn") 
@onready var trash_10  = load("res://Scenes/Trash/Plastic/Bleach/bleach.tscn") 
@onready var trash_11  = load("res://Scenes/Trash/Plastic/MilkJug/milk_jug.tscn") 
@onready var trash_12  = load("res://Scenes/Trash/Plastic/Bottle/bottle.tscn") 

@onready var rand_trash = [
	trash_1,trash_2,trash_3,trash_4,
	trash_5,trash_6,trash_7,trash_8,
	trash_9,trash_10,trash_11,trash_12]
	
func _on_spawn_timer_timeout() -> void:
	var trash_index = randi_range(0,11)
	var trash_instance = rand_trash[trash_index].instantiate() 
	var random_point := Vector2(
		randf_range(-half_size.x, half_size.x),
		randf_range(-half_size.y, half_size.y)
	)
	
	trash_instance.position = random_point
	get_tree().get_root().add_child(trash_instance)
