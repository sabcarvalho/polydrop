extends Node
class_name Hole

signal _on_piece_entered

@export var direction: int = 0
@export var tipo_peca: String

@onready var effect: AudioStreamPlayer2D = %CatchEffect

func _on_body_entered(body: Node2D) -> void:
	if body is Piece:
		if body.tipo_peca == tipo_peca:
			if Global.efeitos_ligado:
				effect.play() 
			body.disappear()
			await get_tree().create_timer(0.5).timeout
			_on_piece_entered.emit()
