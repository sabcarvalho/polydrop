extends Node2D

@export var volButton: Button
@onready var triangle: Piece = %Triangle
func _ready() -> void:
	await get_tree().create_timer(1).timeout
	triangle.change_direction(Vector2(0,1))


func _on_volume_pressed() -> void:
	Global.audio_ligado = not Global.audio_ligado
	print(Global.audio_ligado)
	if Global.audio_ligado:
		MusicaFundo.play()
	else:
		MusicaFundo.stop()
