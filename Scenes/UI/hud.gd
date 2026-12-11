extends CanvasLayer

@onready var bar: ProgressBar = $Barra/VBox/Linha/Bar
@onready var percent: Label = $Barra/VBox/Linha/Percent
@onready var menu: Control = $Menu
@onready var title: Label = $Menu/Panel/Margin/VBox/Title
@onready var text: Label = $Menu/Panel/Margin/VBox/Text
@onready var button: Button = $Menu/Panel/Margin/VBox/Button

var finished := false


func _ready() -> void:
	GameState.influence_changed.connect(_on_influence_changed)
	GameState.victory.connect(_on_victory)
	GameState.game_over.connect(_on_game_over)
	button.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	if finished:
		get_tree().reload_current_scene()
	else:
		menu.hide()
		GameState.start()


func _on_influence_changed(value: float) -> void:
	bar.value = value
	percent.text = "%d%%" % int(value)
	bar.modulate = Color(1, 0.5, 0.5) if value < 0 else Color.WHITE


func _on_victory() -> void:
	show_end("Cidade limpa!", "A cidade aprendeu a descartar o lixo do jeito certo.")


func _on_game_over() -> void:
	show_end("Game over", "A cidade desaprendeu de vez e o lixo tomou conta.")


func show_end(head: String, body: String) -> void:
	finished = true
	title.text = head
	text.text = body
	button.text = "Jogar de novo"
	menu.show()
