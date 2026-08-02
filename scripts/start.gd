extends Node2D

@onready var triangle: Piece = %Triangle
@export var configs: Configs


func _ready() -> void:
	await get_tree().create_timer(1).timeout
	triangle.change_direction(Vector2(0,1))

func _on_configuracoes_pressed() -> void:
	configs.show_popup()
