extends CanvasLayer

@onready var bar: ProgressBar = $Barra/VBox/Linha/Bar
@onready var percent: Label = $Barra/VBox/Linha/Percent
@onready var positive_modulate: Color = bar.modulate


func _ready() -> void:
	GameState.influence_changed.connect(_on_influence_changed)
	_on_influence_changed(GameState.influence)


func _on_influence_changed(value: float) -> void:
	bar.value = value
	percent.text = "%d%%" % int(value)
	bar.modulate = Color(1, 0.5, 0.5) if value < 0 else positive_modulate
