extends Node2D


@onready var trash_cleaner = $TrashCleaner
@onready var timer = $SpawnTimer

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
	
var cleaning_mode = false

signal litter
	
func _on_spawn_timer_timeout() -> void:
	if !cleaning_mode:
		emit_signal("litter")
		var trash_index = randi_range(0,11)
		var trash_instance = rand_trash[trash_index].instantiate() 
		var parent_ref = get_parent()
		trash_instance.scale = parent_ref.scale/5
		var trash_zone = get_tree().root.get_node("Main").get_node("TrashZone")
		trash_zone.add_child(trash_instance)
		trash_instance.global_position = parent_ref.global_position
	
func timer_update(new_timer):
	timer.wait_time = new_timer

func _on_trash_cleaner_area_entered(area: Area2D) -> void:
	if cleaning_mode and area is TrashItem:
		emit_signal("litter")
		if area.draggable:
			MouseState.is_dragging = false
			area.queue_free()
