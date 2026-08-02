extends CanvasLayer
class_name Configs

@export var musica: BaseButton
@export var efeitos: BaseButton

func show_popup():
	self.show()
	if not Global.musica_ligada:
		musica.button_pressed = true
	if not Global.efeitos_ligado:
		efeitos.button_pressed = true


func _on_volume_musica_pressed() -> void:
	Global.musica_ligada = not Global.musica_ligada
	if Global.musica_ligada:
		MusicaFundo.play()
	else:
		MusicaFundo.stop()


func _on_volume_efeitos_pressed() -> void:
	Global.efeitos_ligado = not Global.efeitos_ligado


func _on_button_pressed() -> void:
	self.hide()
