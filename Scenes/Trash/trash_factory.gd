class_name TrashFactory

const ITEMS: Array[PackedScene] = [
	preload("res://Scenes/Trash/Glass/BeerBottle/beer_bottle.tscn"),
	preload("res://Scenes/Trash/Glass/GlassBottle/glass_bottle.tscn"),
	preload("res://Scenes/Trash/Glass/Jar/jar.tscn"),
	preload("res://Scenes/Trash/Metal/SodaCan/soda_can.tscn"),
	preload("res://Scenes/Trash/Metal/TinCan/tin_can.tscn"),
	preload("res://Scenes/Trash/Metal/TunaCan/tuna_can.tscn"),
	preload("res://Scenes/Trash/Paper/CardboardBox/cardboard_box.tscn"),
	preload("res://Scenes/Trash/Paper/Newspaper/newspaper.tscn"),
	preload("res://Scenes/Trash/Paper/PaperBag/paper_bag.tscn"),
	preload("res://Scenes/Trash/Plastic/Bleach/bleach.tscn"),
	preload("res://Scenes/Trash/Plastic/MilkJug/milk_jug.tscn"),
	preload("res://Scenes/Trash/Plastic/Bottle/bottle.tscn"),
]


static func random_item() -> TrashItem:
	var item: TrashItem = ITEMS.pick_random().instantiate()
	item.scale = Vector2.ONE * TrashItem.LITTER_SCALE
	return item
